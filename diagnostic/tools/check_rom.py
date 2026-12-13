#!/usr/bin/env python3
"""Instruction subset model with banked RAM and polled UART; not cycle accurate."""
from pathlib import Path
p=Path(__file__).resolve().parents[1]/'build'
r=(p/'diag-v10-16k.bin').read_bytes(); full=(p/'diag-v10-512k.bin').read_bytes()
assert len(r)==16384 and len(full)==524288 and full[:16384]==r and set(full[16384:])=={255}
assert r[-2:]==b'\xc0\x00'
def run(fault=None, quick=False, cf=False, vdp=False, integration=None, fast_boot=False):
    ram=bytearray(524288); pages=[0]*4; enabled=False; lcr=0; tx=bytearray(); writes=[]; polls=0; count=0
    pc=0xc000; a=b=x=y=sp=u=0; z=False; carry=False; cc=0; swi_count=0; ram_fetch=0
    rx=[bytearray(),bytearray()]; txb=bytearray(); lcrb=0; phase=0
    regs=[0]*8; ide_status=0x50; ide_data=bytearray(); ide_pos=0; ide_mode=0; ide_lba=0; ide_writes=0; disk={}; original=bytes((i*7+3)&255 for i in range(512)); cf_phase=0; cf_prompt_len=-1; flush_count=0
    ident=bytearray(512); ident[99]=2; ident[120:124]=(0x20000).to_bytes(4,'little')
    if fault not in ('cf_old','cf_invalid'):ident[167]=0x50
    if fault=='cf_invalid':ident[167]=0xff
    for offset,size,value in [(54,40,b'MODEL TEST'),(20,20,b'SERIAL TEST'),(46,8,b'1.0')]:
        value=value.ljust(size,b' '); ident[offset:offset+size]=bytes(value[i^1] for i in range(size))
    vr=bytearray(16384); vreg=[0]*8; vaddr=0; vlatch=None; vflag=False; vphase=0; irq_count=0; vprompt=-1
    ier=[0,0]; mcr=[0,0]; tx_pending=False; sent_input=False; integration_phase=0; integration_prompt=-1; dp=0; integration_irq_pages=[]; irq_cf_count=0
    def address(addr):
        page=pages[addr>>14] if enabled else 0
        if fault=='alias' and page==0x21: page=0x20
        if fault=='high_alias' and page==0x3f: page=0x3e
        if fault=='window3_alias' and addr>=0xc000 and page==0x3f: page=0x3e
        return page,addr&0x3fff
    def read(addr):
        nonlocal ide_status,ide_pos,vaddr,vlatch,vflag,tx_pending
        if addr==0xfe99:
            vlatch=None
            if fault=='vdp_absent':return 255
            val=0x80 if vflag else 0;vflag=False;return val
        if addr==0xfe98:
            val=vr[vaddr];vaddr=(vaddr+1)&0x3fff
            return val^1 if fault=='vdp_bit' else val
        if 0xfe10<=addr<=0xfe17:
            if fault=='cf_absent':return 255
            if fault=='cf_busy' and addr==0xfe17:return 0x80
            i=addr-0xfe10
            if i==7:return ide_status
            if i==0:
                assert ide_status==0x58 and ide_mode==1
                v=ide_data[ide_pos];ide_pos+=1
                if ide_pos==512:ide_status=0x50
                return v
            return regs[i]

        if integration and addr in (0xfec2,0xfeca):
            ch=int(addr==0xfeca)
            if ier[ch]&1 and rx[ch]:return 4
            if ch==0 and ier[0]&2 and tx_pending:
                tx_pending=False
                return 2
            return 1
        if addr in (0xfec5,0xfecd):
            ch=int(addr==0xfecd)
            return 0x20 | bool(rx[ch])
        if addr in (0xfec0,0xfec8):
            ch=int(addr==0xfec8)
            return rx[ch].pop(0) if rx[ch] else 0
        assert not 0xfe00<=addr<=0xfeff,hex(addr)
        page,off=address(addr)
        if page<32:return full[page*16384+off]
        v=ram[(page-32)*16384+off]
        return v^1 if fault=='bit' and page==0x21 and off==0x123 else v
    def write(addr,v):
        nonlocal enabled,lcr,count,lcrb,ide_status,ide_data,ide_pos,ide_mode,ide_lba,ide_writes,flush_count,vaddr,vlatch,tx_pending
        if addr==0xfe99:
            if vlatch is None:vlatch=v
            else:
                if v&0x80:vreg[v&7]=vlatch
                else:vaddr=((v&0x3f)<<8)|vlatch
                vlatch=None
            return
        if addr==0xfe98:
            vr[vaddr]=v;vaddr=(vaddr+1)&0x3fff;return
        if 0xfe10<=addr<=0xfe17:
            i=addr-0xfe10
            if i==0:
                assert ide_status==0x58 and ide_mode==2
                ide_data.append(v)
                if len(ide_data)==512:
                    ide_writes+=1
                    if (fault in ('cf_corrupt','cf_corrupt_mid') and ide_writes==1) or (fault=='cf_restore' and ide_writes==2):ide_data[255 if fault=='cf_corrupt_mid' else 511]^=1
                    disk[ide_lba]=bytes(ide_data);ide_status=0x50
            elif i==7:
                if v==0xef:assert regs[1]==1;ide_status=0x50
                elif v==0xec:ide_data=ident;ide_pos=0;ide_mode=1;ide_status=0x58
                elif v in (0x20,0x30):
                    assert regs[2]==1
                    ide_lba=regs[3]|regs[4]<<8|regs[5]<<16|(regs[6]&15)<<24
                    ide_pos=0;ide_mode=1 if v==0x20 else 2;ide_status=0x58
                    ide_data=bytearray(disk.get(ide_lba,original)) if v==0x20 else bytearray()
                elif v==0xe7:
                    flush_count+=1
                    if fault=='cf_flush_abort':ide_status=0x51;regs[1]=4
                    else:ide_status=0x50
                else:raise AssertionError(hex(v))
            else:regs[i]=v
            return

        if 0xfec0<=addr<=0xfec7:
            if len(writes)<9:writes.append((addr,v))
            if addr==0xfec3:lcr=v
            if integration and addr==0xfec4:mcr[0]=v
            if integration and addr==0xfec1 and not lcr&128:
                ier[0]=v;tx_pending=bool(v&2)
            if integration and addr==0xfec2 and v&2:rx[0].clear()
            if addr==0xfec0 and not lcr&128:tx.append(v)
        elif 0xfec8<=addr<=0xfecf:
            if addr==0xfecb:lcrb=v
            if integration and addr==0xfecc:mcr[1]=v
            if integration and addr==0xfec9 and not lcrb&128:ier[1]=v
            if integration and addr==0xfeca and v&2:rx[1].clear()
            if addr==0xfec8 and not lcrb&128:txb.append(v)
        elif 0xfe78<=addr<=0xfe7b:pages[addr-0xfe78]=v
        elif addr==0xfe7c:enabled=bool(v&1) and fault!='disabled'
        else:
            assert not 0xfe00<=addr<=0xfeff
            page,off=address(addr)
            if page>=32:ram[(page-32)*16384+off]=v;count+=1
    def fetch():
        nonlocal pc,ram_fetch
        if enabled and pages[pc>>14]>=32:ram_fetch+=1
        assert 0xc000<=pc<0xfe00 or 0xff00<=pc<0xfff8 or 0x7000<=pc<0x7100 or 0x0200<=pc<0x0260,hex(pc)
        v=read(pc);pc+=1;return v
    def word():return fetch()*256+fetch()
    def push(v):
        nonlocal sp
        sp=(sp-1)&65535;write(sp,v)
    def pull():
        nonlocal sp
        v=read(sp);sp=(sp+1)&65535;return v
    if fast_boot:
        # Optional integration smoke test: run real boot UART/MMU init,
        # then skip slow destructive startup RAM/stack checks in this model only.
        listing=(p/'diag-v10.lst').read_text().splitlines()
        ram_entry=int(next(line[:4] for line in listing if line.endswith('ldx #BANK0')),16)
        menu_entry=int(next(line[:4] for line in listing if line.endswith('ldx #MENU_MSG')),16)
    for step in range(45000000):
        if fast_boot and pc==ram_entry and enabled:
            sp=0xc000;pc=menu_entry

        if fault in ('high_alias','window3_alias') and phase==0 and tx.endswith(b'DIAG> '):
            rx[0].extend(b'8' if fault=='high_alias' else b'9');phase=1
        if cf and not rx[0] and tx.endswith(b'DIAG> ') and len(tx)!=cf_prompt_len:
            cf_prompt_len=len(tx)
            cmds=[b'C',b'D',b'E0000123',b'F0000123',b'G0000123X',b'G0000123WRITE']
            if fault in ('cf_absent','cf_busy'):cmds=[b'C']
            if fault=='cf_range':cmds=[b'G0020000WRITE']
            if fault in ('cf_corrupt','cf_corrupt_mid'):cmds=[b'G0000123WRITE']
            if fault in ('cf_restore','cf_flush_abort'):cmds=[b'G0000123WRITE']
            if fault=='cf_zero':cmds=[b'G0000000']
            if cf_phase==len(cmds):break
            rx[0].extend(cmds[cf_phase]);cf_phase+=1
        if not cf and not vdp and not integration and fault is None and not rx[0] and not rx[1] and tx.endswith(b'DIAG> '):
            if phase==0 and quick:rx[0].extend(b'A');phase=8
            elif phase==0:rx[0].extend(b'4abc\x1b');phase=1
            elif phase==1:rx[0].extend(b'5');phase=2
            elif phase==3:rx[0].extend(b'6');phase=4
            elif phase==4 and tx.count(b"AUTOMATIC TESTS PASSED")==2:rx[0].extend(b'7');phase=5
            elif phase==5 and b'FULL RAM TEST PASSED' in tx:rx[0].extend(b'8');phase=6
            elif phase==6 and tx.count(b'BANK INDEPENDENCE TEST PASSED')==2:rx[0].extend(b'9');phase=7
            elif phase==7 and b'ALL FOUR MMU WINDOWS PASSED' in tx:rx[0].extend(b'A');phase=8
            elif phase==8 and tx.count(b'ROM TO RAM EXECUTION TEST PASSED')==1:rx[0].extend(b'B');phase=9
            elif phase==9 and b'RAM VECTOR TEST PASSED' in tx and tx.count(b'ROM TO RAM EXECUTION TEST PASSED')==2:break
        if phase==2 and tx.endswith(b'ESC on A or B exits.\r\n'):
            rx[1].extend(b'XYZ\x1b');phase=3
        if vdp and not rx[0] and tx.endswith(b'DIAG> ') and len(tx)!=vprompt:
            vprompt=len(tx)
            cmds=[b'I',b'J',b'K',b'LY',b'Mabcd\x1b',b'N',b'O706',b'P1800']
            if fault=='vdp_absent':cmds=[b'K']
            if fault=='vdp_bit':cmds=[b'I']
            if fault in ('vdp_stray','vdp_noirq','vdp_slow'):cmds=[b'LY']
            if fault is None and vphase==4:assert vreg[1]==0xd0 and vreg[7]==0xf4
            if vphase==len(cmds):break
            rx[0].extend(cmds[vphase]);vphase+=1
        if integration and not rx[0] and tx.endswith(b'DIAG> ') and len(tx)!=integration_prompt:
            integration_prompt=len(tx)
            if integration_phase==1:break
            rx[0].extend(integration.encode()+b'Y');integration_phase=1
        if integration in ('Q','R','T') and not sent_input and ier[int(integration=='R')]&1:
            rx[int(integration=='R')].extend(b'AXC' if fault=='irq_bad_rx' else b'ABC');sent_input=True
        if (vdp or integration) and step%(16000 if fault=='vdp_slow' else 400)==0:vflag=True
        if (vdp or integration) and not cc&0x10 and ((vflag and vreg[1]&0x20 and fault!='vdp_noirq') or fault=='vdp_stray' or (integration and fault!='irq_uart_off' and ((mcr[0]&8 and ier[0]&1 and rx[0]) or (mcr[1]&8 and ier[1]&1 and rx[1]) or (mcr[0]&8 and ier[0]&2 and tx_pending)))):
            if fault=='vdp_stray':vflag=False
            for v in (pc,u,y,x):push(v&255);push(v>>8)
            push(dp);push(b);push(a);push((cc&~5)|0x80|(4 if z else 0)|int(carry));cc|=0x10
            pc=read(0xfff8)*256+read(0xfff9);irq_count+=1
            if integration:
                integration_irq_pages.append(tuple(pages))
                if ide_status==0x58:irq_cf_count+=1
        op=fetch()
        if op==0x1a:
            v=fetch();cc |= v;carry=carry or bool(v&1)
        elif op==0x1c:
            v=fetch();cc &= v;carry=carry and bool(v&1)
        elif op==0x8a:a|=fetch();z=a==0
        elif op==0x86:a=fetch();z=a==0
        elif op==0xb6:a=read(word());z=a==0
        elif op==0xf6:b=read(word());z=b==0
        elif op==0xb7:write(word(),a);z=a==0
        elif op==0x8e:x=word();z=x==0
        elif op==0x10:
            sub=fetch()
            if sub==0x8e:y=word();z=y==0
            elif sub==0xce:sp=word();z=sp==0
            elif sub==0x8c:z=y==word()
            else:raise AssertionError(hex(sub))
        elif op==0x11:
            sub=fetch()
            if sub==0x8c:z=sp==word()
            elif sub==0x83:z=u==word()
            else:raise AssertionError(hex(sub))
        elif op==0xce:u=word();z=u==0
        elif op==0x1f:
            sub=fetch()
            if sub==0x98:a=b
            elif sub==0x89:b=a
            elif sub==0x8b:dp=a
            elif sub==0xb8:a=dp
            else:
                v={0x10:x,0x30:u,0x20:y}[sub];a=v>>8;b=v&255
        elif op==0x33:
            mode=fetch();assert mode in (0x41,0x5f);u=(u+(1 if mode==0x41 else -1))&65535
        elif op==0x31:assert fetch()==0x3f;y=(y-1)&65535;z=y==0
        elif op==0x30:assert fetch()==2;x=(x+2)&65535;z=x==0
        elif op==0x5c:b=(b+1)&255;z=b==0
        elif op==0x5a:b=(b-1)&255;z=b==0
        elif op==0x44:carry=bool(a&1);a>>=1;z=a==0
        elif op==0x84:a&=fetch();z=a==0
        elif op in (0x7c,0x7a,0x78,0x79,0x7d):
            addr=word();v=read(addr)
            if op==0x7d:z=v==0;continue
            if op==0x7c:v=(v+1)&255
            elif op==0x7a:v=(v-1)&255
            else:
                old=carry;carry=bool(v&128);v=((v<<1)|(int(old) if op==0x79 else 0))&255
            write(addr,v);z=v==0
        elif op==0xbb:a=(a+read(word()))&255;z=a==0
        elif op==0xb1:v=read(word());z=a==v;carry=a<v
        elif op==0xbc:addr=word();v=read(addr)*256+read(addr+1);z=x==v;carry=x<v
        elif op==0xfd:addr=word();write(addr,a);write(addr+1,b);z=(a|b)==0
        elif op==0xc8:b^=fetch();z=b==0
        elif op==0xf7:write(word(),b);z=b==0
        elif op==0xf1:z=b==read(word())
        elif op==0xc6:b=fetch();z=b==0
        elif op==0xc1:v=fetch();z=b==v;carry=b<v
        elif op==0x8b:a=(a+fetch())&255;z=a==0
        elif op==0x34:
            assert fetch()==0x16
            push(x&255);push(x>>8);push(b);push(a)
        elif op==0x35:
            assert fetch()==0x16
            a=pull();b=pull();x=pull()*256+pull()
        elif op==0xbd:
            target=word();push(pc&255);push(pc>>8);pc=target
        elif op==0x39:pc=pull()*256+pull()
        elif op==0x3f:
            assert pages==[32,33,34,35] and sp==0xc000
            for v in (pc,u,y,x):push(v&255);push(v>>8)
            push(0);push(b);push(a);push((cc&~4)|0x80|(4 if z else 0));cc|=0x50
            pc=read(0xfffa)*256+read(0xfffb);assert pc==0xf500;swi_count+=1
        elif op==0x3b:
            cc=pull();assert cc&0x80;z=bool(cc&4);carry=bool(cc&1)
            a=pull();b=pull();dp=pull();x=pull()*256+pull();y=pull()*256+pull();u=pull()*256+pull();pc=pull()*256+pull()
        elif op in (0xa6,0xa7,0xa1,0xe7,0xe1):
            mode=fetch()
            if mode==0xe4:
                if op==0xa6:a=read(sp);z=a==0
                else:assert op==0xa7;write(sp,a);z=a==0
                continue
            if mode in (0x84,1):
                assert op==0xa6;a=read(x+(mode==1));z=a==0;continue
            if mode==0xa0:
                if op==0xa6:a=read(y);z=a==0
                elif op==0xa7:write(y,a);z=a==0
                elif op==0xa1:z=a==read(y)
                else:raise AssertionError(hex(op))
                y=(y+1)&65535
                continue
            assert mode==0x80
            if op==0xa6:a=read(x);z=a==0
            elif op==0xa7:write(x,a);z=a==0
            elif op==0xe7:write(x,b);z=b==0
            elif op==0xe1:z=b==read(x)
            else:z=a==read(x)
            x=(x+1)&65535
        elif op==0x8c:z=x==word()
        elif op==0x81:v=fetch();z=a==v;carry=a<v
        elif op==0xc5:z=(b&fetch())==0
        elif op==0x7e:pc=word()
        elif op==0x6e:assert fetch()==0xa4;pc=y
        elif op in (0x20,0x26,0x27,0x25,0x22,0x24,0x23):
            d=fetch();d=d-256 if d>=128 else d
            if op==0x20 and d==-2:break
            if op==0x20 or (op==0x26 and not z) or (op==0x27 and z) or (op==0x25 and carry) or (op==0x22 and not carry and not z) or (op==0x24 and not carry) or (op==0x23 and (carry or z)):pc+=d
        else:raise AssertionError(f'Unexpected opcode {op:02x}')
    else:raise AssertionError('Timeout')
    assert writes[:9]==[(0xfec3,3),(0xfec1,0),(0xfec3,0x83),(0xfec0,1),(0xfec1,0),(0xfec3,3),(0xfec2,7),(0xfec4,3),(0xfec0,ord('R'))]
    assert pages==[32,33,34,0]
    out=tx.decode('ascii')
    if integration:
        assert not ier[0] and not ier[1] and not vreg[1]&0x20 and cc&0x10 and sp==0xc000 and ide_writes==0
        if integration=='Z':
            assert ('AUTO IRQ SUMMARY (hex): PASS=05 FAIL=00' if not fault else 'AUTO IRQ SUMMARY (hex): PASS=04 FAIL=01') in out, out[-4000:]
            if not fault: assert (32,33,34,35) in integration_irq_pages and (32,36,34,0) in integration_irq_pages and irq_cf_count>0
        elif fault:
            assert 'INTEGRATED IRQ TEST FAILED' in out,out[-2500:]
        else:
            assert 'INTEGRATED IRQ TEST PASSED' in out,out[-2500:]
            if integration=='U':assert (32,33,34,35) in integration_irq_pages and b'!Hex:' in tx
            if integration=='W':assert (32,36,34,0) in integration_irq_pages
            if integration=='V':assert irq_cf_count>0
        return out
    if vdp:
        if fault=='vdp_absent':assert 'VBLANK POLLING FAILED' in out
        elif fault=='vdp_bit':assert 'VRAM FAIL' in out
        elif fault in ('vdp_stray','vdp_noirq'):assert 'VDP IRQ TEST FAILED' in out
        elif fault=='vdp_slow':assert 'VDP IRQ / DIVIDE BY 6 PASSED' in out and irq_count==60 and sp==0xc000 and u<16
        # Normal suite checks the display state before M reinitializes it.
        else:
            assert all(k in out for k in ('VDP VRAM TEST PASSED','VDP text test','VBLANK POLLING PASSED','VDP IRQ / DIVIDE BY 6 PASSED')),out[-2000:]
            assert irq_count==60 and vreg[1]==0xc0 and vreg[7]==6 and sp==0xc000 and cc&0x10
            assert vr[0x1800:0x1820]==bytes(i*8 for i in range(8) for _ in range(4)) and vr[0x2000:0x2008]==bytes([0xf1,0xa1,0x21,0x71,0x61,0xd1,0x41,0x11])
            assert 'Color $06\r\n02\r\n04\r\n0F\r\n01' in out
            assert 'Graphics I: 8 vertical' in out and 'Register write issued' in out and '00 00 00 00 08 08 08 08' in out
        return out
    if cf:
        if fault in ('cf_absent','cf_range','cf_busy'):assert 'CF TEST FAILED' in out and ide_writes==0
        elif fault=='cf_zero':assert 'LBA 0 protected' in out and ide_writes==0 and flush_count==0
        elif fault=='cf_flush_abort':assert 'Failure stage $04 Status $51 Error $04' in out and 'RESTORE FAILED!' in out and flush_count==2
        elif fault in ('cf_corrupt','cf_corrupt_mid'):
            assert 'Test pattern FAILED' in out and 'Original sector restored' in out and disk[0x123]==original and ide_writes==2
            assert ('Remaining incl mismatch $0101' if fault=='cf_corrupt_mid' else 'Remaining incl mismatch $0001') in out
        elif fault=='cf_restore':assert 'RESTORE FAILED!' in out and '03 0A 11 18' in out and ide_writes==2
        else:
            assert all(k in out for k in ('IDE REGISTER TEST PASSED','CF IDENTIFY / 8-bit / LBA28 PASSED','MODEL TEST','FOUR SECTORS READ TWICE / COMPARED PASSED','Write cancelled.','CF WRITE / VERIFY / RESTORE PASSED')),out[-4000:]
            assert ide_writes==2 and disk[0x123]==original and len(disk)==1
            assert flush_count==(0 if fault in ('cf_old','cf_invalid') else 2)
            assert ('FLUSH CACHE SKIPPED' if fault in ('cf_old','cf_invalid') else 'FLUSH CACHE $E7 PASS') in out
            assert '03 0A 11 18' in out and 'LBA $00000126' in out
        return out
    if fault is None:
        if quick:
            assert out.count('AUTOMATIC TESTS PASSED')==3 and 'FAIL' not in out and enabled and phase==9 and swi_count==1 and ram_fetch>0 and sp==0xc000
            return out
        assert out.count('AUTOMATIC TESTS PASSED')==7 and 'FAIL' not in out and enabled and phase==9 and swi_count==1 and ram_fetch>0 and 'abc' in out and txb==b'XYZ' and sp==0xc000 and 'ALL FOUR MMU WINDOWS PASSED' in out and out.count('MMU mapping restored, stack reinitialized.')==3
    elif fault in ('high_alias','window3_alias'):
        assert 'TEST STOPPED' in out and out.count('AUTOMATIC TESTS PASSED')==1
        assert ('BANK INDEPENDENCE TEST PASSED' not in out if fault=='high_alias' else 'Window 3: execute from Flash alias' in out and 'ALL FOUR MMU WINDOWS PASSED' not in out)
    else:assert 'TEST STOPPED' in out and 'AUTOMATIC TESTS PASSED' not in out
    return out
if __name__=='__main__':
    import sys
    if '--irq' in sys.argv or '--irq-fast' in sys.argv:
        fast='--irq-fast' in sys.argv
        if fast:print('NOTE: startup RAM/stack tests skipped in fast model only.',flush=True)
        for key in 'QRSTUVWXYZ':
            print(run(integration=key,fast_boot=fast),end='');print('PASS: integration '+key,flush=True)
        print(run(integration='Q',fault='irq_bad_rx',fast_boot=fast),end='');print('PASS: incorrect RX detection',flush=True)
        print(run(integration='Z',fault='cf_absent',fast_boot=fast),end='');print('PASS: Z CF absent, continue and count failure',flush=True)
        sys.exit(0)
    if '--vdp' in sys.argv:
        for f in (None,'vdp_absent','vdp_bit','vdp_stray','vdp_slow','vdp_noirq'):
            print(run(fault=f,vdp=True),end='');print('PASS: VDP model '+str(f))
        sys.exit(0)
    if '--full' not in sys.argv:
        print(run(quick=True),end='')
        print(run(cf=True),end='')
        print(run(fault='cf_absent',cf=True),end='')
        for fault in ('cf_busy','cf_range','cf_corrupt','cf_corrupt_mid','cf_restore','cf_old','cf_invalid','cf_flush_abort','cf_zero'):
            print(run(fault=fault,cf=True),end='')
            print('PASS: '+fault+' fault (model)')
        print('PASS: CF register, identify, read, repeated read, cancel, write/verify/restore, absent card (model)')
        print('PASS: boot, 48KB RAM, stack, A/B RAM execution and SWI/RTI (limited model)')
        sys.exit(0)
    print(run(),end='')
    for fault in ('disabled','alias','bit','high_alias','window3_alias'):
        print('PASS: detects '+fault+' fault: '+run(fault).splitlines()[-2])
    print('PASS: stack, nested calls, UART A/B echo, ESC exit, menu RAM retest (limited model)')
    print('PASS: all 32 pages, all four windows, cross-window writes, stack restoration (limited model)')
    print('PASS: RAM execution, SWI vector fetch, full interrupt frame and RTI (limited model)')
    print('PASS: image layout, normal and fault cases (limited model)')
