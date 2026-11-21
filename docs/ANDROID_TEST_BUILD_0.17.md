# Androidテスト版 0.17.0

[鬼問戦記のAPKをダウンロード](https://github.com/djnagodjango1000-glitch/toukiden-quiz/raw/refs/heads/codex/apk-0.17.0/android/kimon-senki-0.17.0-debug.apk)

Android 7.0以上の64ビットARM向けデバッグ署名版。ログインなしで起動し、任務、クイズ、育成、セーブを端末内で処理する。通信権限、課金、広告は含まない。

戦闘中にアプリが終了すると、次の起動時にその出陣に使った行動力が戻る。任務は最初から再挑戦できる。勝利・敗北・撤退を確定した場合は行動力の消費を保存する。勝利の報酬と進行は結果画面で自動保存する。

0.16.0と同じパッケージ名、署名、セーブ形式を使用している。現在の『鬼問戦記』を削除せずに上書きインストールする。Pixel 6aのAndroid 17での実機検証は未実施。

Android 15エミュレーターでは、x86_64の検証用APKをインストールし、機内モードでGodotのロゴまで表示した。タイトル以降の動作はGodotのヘッドレステストで確認している。

SHA-256 `d943829119fd7ab3ca6a0b47c81652d0d889ececcd227c754fa41ee09336ece9`。署名証明書のSHA-256 `47acf8dc2b64dd402a0f673b5c368438decb46596a96cce5c76dabfc98beed0a`。通信をOS側で禁止したGodotのテスト結果は [TEST_RESULTS.md](../TEST_RESULTS.md) を参照。
