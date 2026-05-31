# MinePlayer

Android 向けローカル動画プレイヤー（Flutter）。  
このアプリは、バイブコーディングで作成しています。

## 概要

- 表示名: **MinePlayer**
- パッケージ ID: `com.trancore.mineplayer`
- 対象: **Android のみ**（minSdk 24）

端末のギャラリー（MediaStore）に加え、手動で追加したファイルや指定フォルダ内の動画を一覧・再生できます。

## 主な機能

### ライブラリ

| 機能 | 説明 |
| --- | --- |
| MediaStore | 端末内の動画をスキャン（初回は動画アクセス権限が必要） |
| 手動追加 | 動画ファイルを個別に追加 |
| 指定フォルダ | ローカルフォルダを登録し、配下を再帰スキャン |
| 検索・ソート・フィルタ | タイトル / 形式名（`mp4` など）、並び替え、未視聴・途中 |
| 表示切替 | リスト / グリッド（いずれもサムネイル表示） |

**フォルダの追加**

- ライブラリ画面の **追加** → **フォルダを追加**
- 設定 → **ライブラリ** → **フォルダを追加**

### 再生

- 続きから視聴（再生位置の保存）
- 外部字幕（`.srt` / `.vtt`）と埋め込み字幕（MKV / MP4 内）
- 再生速度（0.5x〜2.0x、設定でデフォルト変更可）
- 画面ロック（誤操作防止）
- 縦固定 / 再生画面での横画面切替
- Picture-in-Picture（Android 8+）
- バックグラウンド再生と通知コントロール（ホーム移行後も操作可能。アプリ終了・プレイヤー退出で通知は無効化）

### 再生画面のジェスチャー

| 操作 | 動作 |
| --- | --- |
| 左右スワイプ（画面全体） | 早送り / 巻き戻し（中央にオフセット HUD） |
| 左 30%・縦スワイプ | 輝度 |
| 右 70%・縦スワイプ | システム音量 |
| タップ | コントロール表示 / 非表示 |

### プレイリスト・設定

| 種類 | 説明 |
| --- | --- |
| 手動 | ユーザーが作成し、動画を追加 |
| フォルダ | ライブラリ内のフォルダごとに自動生成 |
| 最近見た | 視聴履歴から自動生成 |

- テーマ（システム / ライト / ダーク）
- デフォルト再生速度
- 登録フォルダの管理

## 技術スタック

| 項目 | 採用 |
| --- | --- |
| UI | Flutter（Material 3） |
| 状態管理 | Riverpod |
| ルーティング | go_router（BottomNavigation + フルスクリーン再生） |
| 動画再生 | media_kit |
| ギャラリー | photo_manager |
| 永続化 | SharedPreferences |

## セットアップ

```bash
flutter pub get
flutter run
```

初回起動時に**動画へのアクセス権限**を許可してください。権限がなくても、登録済みの指定フォルダ・手動追加分は利用できます。

### アプリアイコン

**現行（ランチャー）**: Material 版 — `assets/app_icon_material.png`（1024×1024）、透過前景は `assets/app_icon_material_foreground.png`。背景色 `#FFFFFF`（白）、シンボルは青 `#1565C0`。

**保管（マスコット版）**: `assets/app_icon_mascot.png` / `assets/app_icon_mascot_foreground.png`（背景 `#F5B8D4`）。元の `app_icon.png` / `app_icon_foreground.png` も同内容のまま残しています。

変更後は次で各解像度を再生成します。

```bash
dart run flutter_launcher_icons
```

マスコット版に戻す場合は [`pubspec.yaml`](pubspec.yaml) の `flutter_launcher_icons` をマスコット用パス・`#F5B8D4` に差し替えてから、上記コマンドを実行してください。

### ビルドが「Incorrect Java version」で失敗する場合

複数の JDK が入っていると Gradle が混在して失敗することがあります。

1. Flutter の JDK を Android Studio 付属 JBR に固定（推奨）:

```bash
flutter config --jdk-dir="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
```

2. `android/gradle.properties.local.example` を `gradle.properties.local` にコピーし、利用する JDK の行のコメントを外してください（`gradle.properties.local` は gitignore 済み）。変更後は Gradle を再起動:

```bash
cp android/gradle.properties.local.example android/gradle.properties.local
# エディタで org.gradle.java.home の行を 1 つだけ有効化
cd android && ./gradlew --stop && cd .. && flutter run
```

3. ターミナルで `java -version` が **25** などになっている場合も、上記で回避できます。

### 「JVM garbage collector is thrashing」でビルドが落ちる場合

エミュレータと Gradle が同時にメモリを使い、デーモンが停止することがあります。

```bash
cd android && ./gradlew --stop && cd ..
flutter clean
flutter pub get
flutter run
```

`android/gradle.properties` の `org.gradle.jvmargs` はエミュレータ併用向けに **2.5GB** 程度に抑えています。実機のみ・RAM 16GB 以上のマシンでは `-Xmx4096m` や `-Xmx6144m` に上げると速くなることがあります。それでも失敗する場合は他アプリを閉じるか、Android Studio 以外のエミュレータを止めてから再ビルドしてください。

### Kotlin Gradle Plugin (KGP) の WARNING について

ビルド時に次の警告が出ることがあります。

```
Your app uses the following plugins that apply Kotlin Gradle Plugin (KGP): ...
```

**対応済み（アプリ側）**

- `android/app/build.gradle.kts` に `org.jetbrains.kotlin.android` を適用（`MainActivity.kt` 用）
- `android.builtInKotlin=false` / `android.newDsl=false`（依存プラグインとの互換のため）
- 輝度・音量などは自前の MethodChannel で実装

**残る警告について**

`file_picker` / `photo_manager` / `shared_preferences_android` / `wakelock_plus` / `package_info_plus` などは、パッケージ側がまだ Built-in Kotlin（AGP 9）へ移行していないため、Flutter が警告を出します。現時点では **ビルドは続行可能** です。

`android.builtInKotlin=true` にすると未移行プラグインでビルドが失敗するため、当面は `false` のまま運用します。

## アーキテクチャ

Feature-first + Riverpod + Repository 構成です。

```
main.dart          … 起動処理、SharedPreferences の DI
app.dart           … MaterialApp.router、テーマ
router/            … GoRouter 定義
shell/             … BottomNavigationBar
core/              … 機能横断のモデル・永続化・サービス
features/          … 画面単位の UI・Provider
```

**データフロー（ライブラリ）**

```
VideoRepository ──┐
ManualVideoRepository ──┼── LibraryRepository ── videoListProvider
DirectoryVideoRepository ──┘         │
                                       ▼
                          filterAndSortVideos（検索・フィルタ・ソート）
                                       │
                                       ▼
                              LibraryScreen
```

**依存性注入**

- `SharedPreferences` は `sharedPreferencesProvider` として `main.dart` で 1 回だけ override
- 各 Repository・設定 Notifier が同 Provider 経由で prefs を参照

## プロジェクト構成

```
lib/
  main.dart
  app.dart
  router/
    app_router.dart
  shell/
    main_shell.dart
  core/
    constants/        # 再生速度・視聴しきい値
    models/           # VideoItem, Playlist, LibraryPreferences など
    providers/        # sharedPreferences, videoList
    repositories/     # MediaStore, 手動追加, 指定フォルダ, ライブラリ統合
    services/         # 権限, 音量, 輝度, PiP, 字幕, 削除 など
    utils/            # 拡張子判定, 時間表示, フィルタ/ソート
    navigation/       # プレイヤー画面への遷移
    widgets/          # VideoThumbnail, PlaybackLifecycleWrapper
  features/
    library/
      library_screen.dart
      providers/      # 表示設定, フィルタ済み一覧, 動画操作
      widgets/        # リスト/グリッド, 追加シート, アクションメニュー
    player/
      player_screen.dart
      controllers/    # 再生, 字幕, ジェスチャー HUD
      services/       # バックグラウンド再生, セッション管理
      widgets/        # コントロール, ジェスチャー, 字幕選択
    playlist/
      playlists_screen.dart
      playlist_detail_screen.dart
      providers/
      widgets/
    settings/
      settings_screen.dart
      app_settings_provider.dart
      player_settings_provider.dart
      providers/

android/app/src/main/kotlin/com/trancore/mineplayer/
  MainActivity.kt     # 輝度・音量・PiP の MethodChannel

test/
  playback_resume_test.dart
  file_format_test.dart
  manual_video_repository_test.dart
  directory_video_repository_test.dart
  widget_test.dart
```

## テスト

```bash
flutter test
flutter analyze
```

| テスト | 対象 |
| --- | --- |
| `playback_resume_test.dart` | 続きから再生の seek 判定 |
| `file_format_test.dart` | 拡張子判定・検索 |
| `manual_video_repository_test.dart` | 手動追加パスの永続化 |
| `directory_video_repository_test.dart` | フォルダスキャン |
| `widget_test.dart` | 設定画面の表示 |
