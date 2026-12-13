# RCBus-6809E Diagnostic ROM v1.0

完成版候補。実機確認済みのv0.9から個別診断を維持し、選択文字のエコーとZの統合IRQ自動診断を追加。HD63C09E、6809互換モード、OSC 12MHz/E=3MHz、512KiB Flash/RAM、16C2552、CF/IDE、TMS9918A。v1.0自身は実機未試験。

## 書き込み・起動

- `build/diag-v10-512k.bin` をSST39SF040の先頭から書き込む。16KiB版は `build/diag-v10-16k.bin`。リセットベクタは物理ROM $3FFE–$3FFFに配置。
- UART Aを115200bps、8N1、フロー制御なしで接続。VDP I/Oは$98/$99、IRQはINT側。UARTとVDPの出力分離回路を確認する。
- `RCBus-6809E Diagnostic ROM v1.0` と起動時RAM/stack/subroutine PASSを確認。
- 試験中はRAM/VRAMの内容が破壊される。Gは予備CF専用。Z、V、E、FはCF媒体への書込みなし。

## メニュー

| Key | 機能 | 操作/備考 |
|---|---|---|
| 1/6 | 基本RAM・スタック・サブルーチン自動試験 | RAM上書き |
| 2/3 | スタック＋サブルーチン / サブルーチン | 自動 |
| 4/5 | UART A/B echo | ESC終了 |
| 7/8/9 | 512KiB RAM、32バンク独立性、全窓 | RAM上書き |
| A/B | 全RAM実行 / SWI・RTI | RAM上書き |
| C/D | IDEレジスタ / IDENTIFY | CF媒体変更なし |
| E/F | 指定LBAダンプ / 4セクタ2回比較 | 7桁大文字hex、Enter不要 |
| G | CF書込み、比較、元データ復元 | 予備CF限定、LBA0禁止、WRITEで確認 |
| H | ヘルプ | メニュー表示 |
| I | VRAM全16KiB、6パターン | VRAM上書き |
| J | テキスト画面 | 目視 |
| K | VBlankポーリング60回 | 自動 |
| L | VDP IRQ 60回/10tick | 大文字Yで開始 |
| M | 背景色 | キーで次色、ESC終了 |
| N | Graphics Iカラーバー | 目視 |
| O | VDPレジスタ手動書込み | 1桁R番号＋2桁hex、R1 IRQ禁止 |
| P | VRAM64バイトダンプ | 4桁hexアドレス |
| Q/R | UART A/B RX IRQ | Yで開始、A/B端末からABCのみ |
| S | UART A TX IRQ | Yで開始、!が表示 |
| T | VDP+UART A共有IRQ | Yで開始、ABCのみ |
| U | 全RAM VDP+UART TX IRQ | Yで開始、RAM Bank3上書き |
| V | CF読み出し＋タイマーIRQ | Yで開始、LBA0〜63を各2回比較 |
| W | MMU切替＋IRQ | Yで開始、RAM Bank1/4先頭上書き |
| X | VBlank 3600回 | Yで開始、約60秒（60Hz時）、時間を測る |
| Y | IRQレジスタ復元 | メニューY、確認Y |
| Z | S/U/V/W/Y統合IRQ自動診断 | Yで開始、約十数秒（正常時、60Hz想定） |

選択したメニュー文字はエコーされる。入力にはEnter不要。Q/R/Tは`IRQ test running...`の表示後に大文字ABCのみを送信する。Rは操作用Aと入力用Bを区別する。

### Z 自動診断

Z→YでS、U、V、W、Yを順番に実行し、各試験名と従来のカウンタを表示する。正常時の最終表示：

```
AUTO IRQ SUMMARY (hex): PASS=05 FAIL=00
SKIP: other menus (manual; G writes CF). X long test separate.
```

CF初期化失敗など回復可能な失敗はFAILに加算し次へ進む。CF未装着なら通常PASS=04 FAIL=01。コピー失敗やスタックなど致命的エラーで停止する場合は集計されない。CF書込み、入力を伴う試験、長時間X、RAM全領域/VRAMの試験は含まない。ZはIRQ統合スイートであり全機能自動診断ではない。

## ビルド・検証

Python 3、make。`make`でROM、アセンブルリスト、SHA256SUMS生成。

```
make
make verify-irq-fast
make verify-irq
make verify
make verify-full
```

`verify-irq-fast`はモデルの起動時RAM/stack試験のみ省略。Q〜Y、Z正常系、誤受信、ZのCF未装着を検証する。`verify-irq`は起動試験も含む。`verify`は基本/CF/VDP、`verify-full`は長時間RAM/MMU。実機は常に起動時試験を行う。モデルは電気的タイミングや実際の映像を再現しない。結果は`build/verification.txt`参照。

## 技術資料

- [設計・開発・実機試験記録](docs/RCBus6809_FUZIX_開発・実機試験記録.md)：ハードウェア仕様、経緯、バグ修正、試験結果、FUZIX移植の方針。
- [v0.9の詳細説明](README-v09.md)：Q〜Yの期待値とカウンタの詳細。
- [v0.8.1の詳細説明](README-v081.md)：I〜P、CF修正。
- `docs/evidence/`：初期仕様、ユーザー実機ログ、画面写真。公開前にシリアル番号等を確認すること。
- 他のREADME-v*.mdは過去版の説明書。独立配布されなかったv0.4はv0.5の記録に含む。

v1.0は最終版候補、実機での再確認後に安定版として固定する。公開用ライセンスは未指定。
