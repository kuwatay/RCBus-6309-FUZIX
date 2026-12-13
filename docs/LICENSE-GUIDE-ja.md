# 公開前のライセンス確認（管理者向け）

本セットは独自部分をMIT、FUZIXカーネル移植部分をGPL v2とする採用案です。
著作権名義は Yoshitaka Kuwata、年は2026と仮定しています。公開前に権利者が承認してください。
既存の第三者由来部分は元の条件が優先されます。ハードウェア設計とGAME09/GAME09Cは対象外です。

- LICENSE、THIRD_PARTY.md、LICENSES/、patches/LICENSE をプロジェクトへ配置。
- README.md と README-ja.md の旧ライセンス説明を更新（下記参照）。
- 独自ファイルの由来を確認し、必要に応じてMITの著作権表示・SPDX識別子を追記。
- GPL v2 第2条(a)に対応するため、配布する変更済みFUZIXソースの各変更ファイルに変更内容と日付を明示。現行パッチは変更せず保存しており、この作業は未実施。パッチ更新後は再ビルド・ハッシュ比較を行う。
- 上流のCOPYING・著作権表示を維持。ドキュメントやログ中の第三者資料・個人情報も確認。
- CFイメージ・Dockerイメージの公開は個別ライセンスと対応ソース等の確認後。ローカルバックアップは公開しない。

## README.md 置換文案

This repository is a multi-license project. Original project material is licensed under MIT; FUZIX kernel port modifications are licensed under GNU GPL v2. Third-party components retain their original licenses. See [LICENSE](LICENSE) and [THIRD_PARTY.md](THIRD_PARTY.md). Prebuilt CF and container images are not distributed until their redistribution obligations have been reviewed.

## README-ja.md 置換文案

本リポジトリは複数ライセンスで構成されています。独自開発部分はMIT、FUZIXカーネル移植部分はGNU GPL v2とし、第三者のコードには元のライセンスが適用されます。詳細は [LICENSE](LICENSE) と [THIRD_PARTY.md](THIRD_PARTY.md) を参照してください。CF統合イメージとDockerイメージは再配布条件の確認後に公開します。
