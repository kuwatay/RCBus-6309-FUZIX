# RCBus-6309-FUZIX

**HD63C09Eを搭載した自作RCBusコンピュータへのFUZIX移植プロジェクト。**

[English](README.md) | 日本語

RCBus-6309-FUZIXは、バンク切替方式の8ビットコンピュータ上で小規模なUNIXライクOSを動作させるプロジェクトです。既存のFUZIX `rcbus-6809` 版をベースに、シリアルコンソール、OSタイマー、起動処理を対象ハードウェアに合わせ、FUZIX本体への変更を最小限に抑えています。

CFブートローダ、ハードウェア診断ROM、Dockerによるクロス開発環境を提供し、カーネル、標準ユーザーランド、起動用CFイメージをソースから一括構築できます。

## 開発状況

**v1.0-rc1 — 正式版リリース候補（2026年12月12日）。**

Port v0.5とBoot ROM v0.2は実機で自動起動、ルートファイルシステムのマウント、ログイン、シェル起動を確認済みです。先行するv0.4ではファイル作成、バックグラウンドプロセス、OSタイマーの動作も確認しています。

再編したv1.0-rc1では `make all`、`make verify`、`make release` に成功し、カーネルとブートROMが実機確認済みのv0.5の生成物とバイト単位で完全一致しました。正式版v1.0の確定には、新規生成したCFイメージによる最終実機回帰試験が残っています。

2026年12月13日には16 MHz発振器を使用したCPU 4 MHzでのFUZIX起動とCF連続読出し試験にも成功しました。定格外の実験的動作であり、v1.0-rc1の最終実機回帰試験が完了したことを意味するものではありません。

## 特徴

- HD63C09Eを6809互換モード、3 MHzで使用（標準構成）。
- 16 MHz発振器による実験的4 MHz動作。2 MiBのCF連続読出し試験で約93.1 KiB/sを記録。
- 512 KiB SRAM、512 KiB Flash ROM、4ウィンドウのバンク切替MMU。
- 16C2552デュアルUARTによる115200 bpsのシリアルコンソール。
- TMS9918AのVBlank割り込みを6分周した約10 HzのOSタイマー。
- 8ビットIDE/CompactFlashストレージと `hda1` からの自動起動。
- FUZIX標準のライブラリ、init、login、シェル、UNIXコマンド。
- RAM、MMU、CF、割り込みなどを試験するハードウェア診断ROM。
- 固定コミットと3つのパッチによるソースベースのビルド。
- 将来のハードウェア拡張に備え、SD・RTC関連コードを維持。

## ハードウェア構成

| 項目 | 仕様 |
|---|---|
| CPU | Hitachi HD63C09E（6809互換モード） |
| クロック | E/Q 3 MHz（12 MHz発振器）、実験的4 MHz（16 MHz発振器） |
| Flash | SST39SF040、512 KiB |
| RAM | 512 KiB SRAM |
| MMU | 74HCT670、16 KiB × 4ウィンドウ |
| シリアル | 16C2552、UARTクロック1.8432 MHz |
| ビデオ・タイマー | TMS9918A、VBlank約60 Hz |
| ストレージ | 8ビットIDE CF Master、256 MB CFで試験済み |
| バス | RCBus / RC2014系自作システム |

関連するハードウェアプロジェクトは `RCBus-6309` です（技術資料・実機写真・診断ファームウェア。派生設計データはライセンス確認後に公開予定）。公開URL確定後にリンクを追加します。

### I/Oマップ

| アドレス（16進数） | 機能 |
|---|---|
| `FE00–FEFF` | 常時アクセス可能なI/O領域 |
| `FE10–FE17` | CF/IDEレジスタ |
| `FE78–FE7B` | MMUページレジスタ |
| `FE7C` | MMU有効化 |
| `FE98` / `FE99` | VDPデータ / 制御・ステータス |
| `FEC0–FEC7` | UART A（コンソール） |
| `FEC8–FECF` | UART B |

Flashページは `00–1F`、RAMページは `20–3F` です。UARTとVDPはCPUのIRQラインを共有します。本移植版は上記メモリ・I/Oマップを前提としており、すべてのRC2014機でそのまま動作する汎用イメージではありません。

## 初回公開の方針

初回公開では、確認済みのプロジェクトソース、移植パッチ、ビルド環境定義、技術資料を配布します。上流ソース（`FUZIX/`）、生成物（`output/`）、アーカイブ（`release/`）はローカルに保持し、Git管理対象外とします。ビルド済みFUZIXバイナリ、CF・ルートFSイメージ、上流ソースのバンドル、コンテナアーカイブは再配布条件の確認まで公開しません。以下の `make release` はローカル保存用アーカイブの生成であり、GitHubへのアップロードを指示するものではありません。

## ソースからのビルド

### 必要な環境

- Docker、Docker Compose v2が利用できるmacOSまたはLinux。
- ホスト側のGit、GNU互換Make、Bash。
- 初回のソース・ツールチェーン取得用インターネット接続。
- `linux/amd64` コンテナ実行環境（Apple Siliconではエミュレーションを利用）。

Apple Silicon MacのDocker Desktopでビルドを確認しています。コンテナはDebian 12、GCC6809 4.6.4（`gcc6809lw-4.6.4-11.patch`）、LWTOOLS 4.26（リビジョン `5fd002162beb`）、libgccを使用します。

### 一括ビルド

GitHubのリポジトリページに表示されるURLから本プロジェクトをcloneし、そのディレクトリで以下を実行します。

```sh
make setup
make all
make verify
make release
```

`make setup` はFUZIXソースを取得してDocker開発環境を構築します。`make all` はカーネル、ライブラリ、アプリケーション、ファイルシステム、ブートROM、診断ROMを構築します。`make verify` はイメージ構造とSHA-256を検査し、`make release` は最後に成功したビルドを `release/` にまとめます。

既存のFUZIXリポジトリやローカルGit bundleを取得元とする場合：

```sh
FUZIX_URL=/absolute/path/to/FUZIX make setup
```

固定コミットを `git archive` で展開するため、FUZIX作業ツリーの変更には依存しません。内部ビルドターゲットは `rcbus-6809` のまま、プラットフォーム表示名を `rcbus-6309` に変更しています。

その他、`make test-toolchain` でツールチェーンを確認でき、`make shell` でコンテナのシェルに入れます。

## 生成ファイル

```sh
OUT="output/$(cat output/latest)"
ls -lh "$OUT"
```

| ファイル | サイズ | 用途 |
|---|---:|---|
| `boot-v02-512k.bin` | 512 KiB | ブートFlashイメージ |
| `boot-v02-16k.bin` | 16 KiB | 基本ブートROM |
| `diag-v10-512k.bin` | 512 KiB | 診断Flashイメージ |
| `diag-v10-16k.bin` | 16 KiB | 基本診断ROM |
| `cf-image.img` | 17 MiB | 起動用CFイメージ |
| `fuzix.img` | 52 KiB | カーネルイメージ |
| `rootfs.img` | 16 MiB | ルートファイルシステム |
| `fuzix.map`、`*.lst` | — | デバッグ情報 |
| `SHA256SUMS`、`build.log` | — | 整合性・ビルド記録 |

## インストールと起動

1. ROMライタで `boot-v02-512k.bin` をSST39SF040に書き込み、照合します。
2. `cf-image.img` をCFカード全体に対する**rawディスクイメージ**として書き込みます。既存ファイルシステム上へのファイルコピーではありません。動作確認済みの256 MB CFを推奨します。
3. 読み戻し照合を行い、電源を切った状態でFlashとCFを装着します。
4. UART Aにシリアル端末を接続し、**115200 bps、8ビット、パリティなし、ストップビット1、フロー制御なし**に設定します。
5. 電源を投入します。カーネルの照合後、自動的にFUZIXが起動します。日付・時刻を入力し、`root` でログインします（試験用FSのrootパスワードは空です）。

> **注意：** CFイメージの書き込みはパーティションテーブルと先頭17 MiBを上書きします。事前に必要なデータを保存し、対象デバイスを確実に確認してください。ビルドコマンドは物理ディスクへの書き込みを行いません。信頼できない利用者がコンソールにアクセスする場合はrootパスワードを設定してください。

ハードウェア診断時はブートROMの代わりに `diag-v10-512k.bin` を使用します。[診断ROMの説明](diagnostic/README.md)も参照してください。

### 起動ログ例（実機確認済みPort v0.5）

```text
RCBus-6309 FUZIX Boot v0.2
CF 8-bit LBA28 OK. Load: ....
LOAD OK. Verify: ....
VERIFY OK (53248 bytes)
MAGIC 6809 OK. Stub OK.
Starting FUZIX...
FUZIX version 0.5
...
512KiB total RAM, 464KiB available to processes (16 processes max)
Enabling interrupts ... ok.
IDE drive 0: hda: hda1
SD drive 0: no card found
Mounting root fs (root_dev=1, ro): OK
Starting /init
...
login: root
Welcome to FUZIX.
#
```

SD未搭載時の `SD drive 0: no card found` は想定内です。RTC未搭載時は起動時に日付・時刻を入力します。従来のGキー入力は不要で、カーネルは `hda1` を初期指定します。マウント失敗時には起動デバイスの入力を求める仕組みを維持しています。

### 実機シリアルコンソール

<p align="center">
  <img src="images/FUZIX_screen.png" width="75%" alt="RCBus-6309上のFUZIX 0.5シリアルコンソール">
</p>
<p align="center"><em>RCBus-6309上で動作するFUZIX 0.5（2026年12月12日）。</em></p>

この画面は先行する実機動作の記録です。4 MHz試験時の画面ではなく、CFイメージの正確なビルド識別子も確認できません。

### 実験的4 MHz動作（2026年12月13日）

16 MHz発振器を使用するとCPUのE/Qクロックは4 MHzとなり、標準の3 MHzから33.3%上昇します。FUZIXが起動し、以下の読出し専用試験が正常終了しました。

```text
# uptime
 20:51:38 up 00:01, 1 user, load average: 0.75 0.92 0.96
# time dd if=/dev/hda1 of=/dev/null bs=512 count=4096
0+4096 records in
0+4096 records out

real       22.0
user        0.6
sys        20.5
#
```

| 測定項目 | 結果 |
|---|---:|
| 読出しデータ量 | 2 MiB（4096 × 512バイト） |
| 実行時間 | 22.0秒 |
| 実効読出し速度 | 93.1 KiB/s |
| ユーザー／システムCPU時間 | 0.6／20.5秒 |

この値はOS上で `/dev/null` に読み出した実効性能であり、CFバス単体の転送速度やデータ内容の照合結果ではありません。4 MHzでの長時間安定性、総合診断全項目の合格、rc1のCFイメージの同一性は未確認です。3 MHzでの比較測定も未実施です。定格外の動作は保証されないため、標準推奨構成は3 MHzとします。

## CFカードのディスク構成

1セクタは512バイトです。FUZIXファイルシステムはビッグエンディアン、MBRのLBA情報は標準のリトルエンディアンです。

| LBA範囲 | 内容 |
|---|---|
| 0 | MBR・パーティションテーブル |
| 1 | 予約領域 |
| 2–105 | FUZIXカーネル（104セクタ） |
| 106–2047 | 予約領域 |
| 2048–34815 | `hda1`、16 MiBのルートFS、`isize=256` |

統合イメージは17 MiBで、試験に使用した256 MB CFの残りは未割り当てです。この配置はブートROMの固定設定と一致させる必要があります。

## 移植方針と変更内容

FUZIXの基準コミットは `776bfc942c0ce3f5b86e4c48848d154a60ff1cb6` です。

| パッチ（適用順） | 変更内容 |
|---|---|
| `port-v01-uart.patch` | UART初期速度を115200 bpsに変更 |
| `port-v02-vdp-timer.patch` | MC6840タイマーをVDP VBlank処理に置換 |
| `port-v05-autoboot.patch` | hda1自動指定、IDE Masterのみ検索、タイマー診断表示削除、プラットフォーム表示名変更 |

ブートROMは独立して管理します。既存のメモリ管理、ファイルシステム、プロセス管理、標準ユーザーランドを維持し、SD・RTC関連コードも削除していません。

## ディレクトリ構成

```text
bootrom/        ブートローダソース
config/         固定ビルド設定・ディスク配置
diagnostic/     診断ROMソース・ツール
docker/         クロス開発環境の定義
patches/        順序付きFUZIX移植パッチ
scripts/        ソース取得・構築・検証スクリプト
docs/history/   開発履歴
tests/reference/ 参照データ・試験情報
images/         実機シリアルコンソール画面
FUZIX/          上流ソース（ローカル、Git管理対象外）
output/         ビルド成果物（ローカル、Git管理対象外）
release/        アーカイブ（ローカル、Git管理対象外）
```

## 検証とビルド再現性

リリース候補のビルドでは、実機確認済みの以下の生成物が完全一致しました（SHA-256）。

```text
ce3f3427b94e430ae57c759ed615facc502acc75f88a76488e5d66f5b38c7b49  fuzix.img
5c20d3cb5dd27973ad2590e347e2d98900a2d72625e270ac5941ed2bc7ea8bce  boot-v02-512k.bin
```

これはカーネルとROMの再現性を示す結果であり、全ファイルや将来の環境での完全一致を保証するものではありません。Debianタグ、APT依存パッケージ、ファイルシステムの時刻は完全には固定されていません。取得ソースのハッシュは記録しますが、事前に定めた期待値との照合は未対応です。Dockerベースは `BASE_IMAGE` で固定できます。

長期保存には、プロジェクトソース、FUZIXのGit bundle、構築済みDockerイメージ（`docker save`）の保存を推奨します。再配布条件を確認するまでは、これらを公開リポジトリとは別に管理してください。

## 今後の開発

- v1.0-rc1の実機回帰試験と正式版v1.0の確定。
- 4 MHzでの総合診断・長時間安定性試験、3 MHzとの比較測定。
- 第2シリアル端末・シリアルファイル転送への対応。
- SD・RTCハードウェア追加後の動作確認。
- TMS9918Aによるコンソール表示とタイマーの共存。
- HD63C09Eネイティブモード、独立プラットフォームターゲットの検討。

## ライセンス

本リポジトリは複数のライセンスで構成されています。

- 必要な権利を保有する独自開発のコードおよびドキュメント：MITライセンス（第三者由来・FUZIX由来の部分を除く）
- FUZIXカーネルの移植部分：GNU GPL v2
- 第三者のコード：それぞれのオリジナルライセンス

詳細は [LICENSE](LICENSE) および [THIRD_PARTY.md](THIRD_PARTY.md) を参照してください。

## 謝辞

FUZIXの開発と維持に尽力されているAlan Cox（EtchedPixels）氏およびすべてのFUZIXコントリビューターに感謝いたします。

本プロジェクトは、これらの方々の成果によって実現できたものです。
