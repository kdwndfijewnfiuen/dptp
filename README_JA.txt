LiappBypass（旧 nerdsakuraforliapp 相当）

■ GitHub Actions でビルド（推奨）
  1. GitHub で新しいリポジトリを作成
  2. このZIPの中身をすべてアップロードして push
     重要: build-liapp.yml は
       .github/workflows/build-liapp.yml
     の位置にあること
  3. リポジトリの Actions タブを開く
  4. "Build LiappBypass dylib" を選んで Run workflow
  5. 完了後、Artifacts の LiappBypass-dylib をダウンロード
  6. nerdsakuraforliapp.dylib と .plist を端末へ

■ 端末への入れ方（脱獄 + Substrate 系）
  /Library/MobileSubstrate/DynamicLibraries/
    nerdsakuraforliapp.dylib
    nerdsakuraforliapp.plist
  を置いて respring

■ ローカル（Mac）でビルドする場合
  chmod +x build.sh && ./build.sh

■ 注意
  - 非脱獄 + h5gg では使えない
  - 今の LIAPP 5.x では効かない可能性あり
  - IPA改変の改ざん検知は対象外
