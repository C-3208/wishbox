# 🎁 许愿盒 · Wish Box

把想要的东西随时写进去，给每个愿望设好「中奖概率」，到生日 / 元旦 / 想犒劳自己的时候抽一个，抽中就去兑现。

整个应用的本体是 **一个 HTML 文件**（`index.html`），不需要联网、不需要服务器。数据保存在本机的 localStorage 里，谁也拿不走。

它同时提供三种「手机端」形态：**安卓 APK**（WebView 离线壳）、**PWA**（挂到 https 后可在安卓 / iPhone 上装到主屏）、以及浏览器直接打开。

---

## 怎么用

| 想做的事 | 怎么做 |
| --- | --- |
| 打开 | 双击 `index.html`（或双击 `打开许愿盒.bat`），推荐用 Chrome / Edge 打开 |
| 加愿望 | 在「愿望清单」里输入内容 → 选个图标 → 填权重 → 点「加入盒子」 |
| 调概率 | 直接改每个愿望右边的**权重**数字，百分比会自动换算并实时显示 |
| 抽一个 | 点大按钮「抽一个愿望」或直接点盒子，滚一轮之后公布结果 🎉 |
| 兑现 | 抽中后点「兑现它」，或在开奖记录里点 ⬜ 打勾 |
| 暂停 | 点 ⏸ 让某个愿望暂时不参与抽奖（比如已经买到了） |
| 细改 | 点 ✏️ 可以改标题、备注、场合（生日/元旦…）、日期、权重 |
| 备份 | 右上角 ⬇️ 导出 JSON；换设备时用 ⬆️ 导入 |

## 📱 做成手机 App

### 方式一：安卓 APK（WebView 离线壳，推荐）

`android/` 是一个完整的安卓工程，把网页包进 WebView，**不需要联网权限**，数据存在 App 自己的存储里。

**用 GitHub Actions 自动编译（不用装 Android Studio）：**

1. 登录 GitHub → New repository → 起个名字（如 `wishbox`）→ Public → Create repository
2. 把这个 `wishbox` 文件夹里的**所有文件**（含 `android/`、`.github/`、`icons/`）上传：Add file → Upload files → 拖进去 → Commit changes
3. 点仓库顶部 **Actions** → 左侧选 **Build Android APK** → 右侧 **Run workflow** → 绿色按钮
4. 等 2～4 分钟，点进这次运行记录 → 页面下方 **Artifacts** → 下载 `wishbox-apk`（是个 zip）
5. 解压得到 `app-debug.apk` → 传到手机 → 点开安装（首次需允许「安装未知来源应用」）

**或者本地用 Android Studio：**
File → Open → 选 `android` 文件夹 → 等 Gradle 同步完 → 菜单 Build → Build Bundle(s) / APK(s) → Build APK(s)，
产物在 `android/app/build/outputs/apk/debug/app-debug.apk`。

> 说明：Actions 产出的是 **debug 签名** APK，自己用、发给朋友装都没问题；要上架应用商店需要正式签名。
> 以后改了 `index.html`，重新跑一次流程即可 —— 打包时会自动把上一级目录的 `index.html` 复制进 `android/app/src/main/assets/`，不用手动同步。

### 方式二：PWA（安卓 + iPhone 都能「装到主屏」）

需要先放到 `https://` 上（浏览器只允许 https 页面安装）：

- 最简单：打开 <https://app.netlify.com/drop>，把整个 `wishbox` 文件夹拖进去 → 立刻得到一个网址
- 或 GitHub Pages：仓库 Settings → Pages → Source 选 `main` 分支 → 保存，稍等得到 `https://你的用户名.github.io/仓库名/`

然后用手机浏览器打开那个网址：

- **安卓 Chrome**：右上角 ⋮ → 「安装应用」/「添加到主屏幕」（页面右上角也可能自动出现 📲 按钮）
- **iPhone Safari**：底部 分享 → 「添加到主屏幕」

装好后有独立图标、全屏启动、断网也能用。

> 可选：双击 `tools\生成手机图标.bat` 会生成 192 / 512 / maskable / apple-touch 的 PNG 图标。
> 不生成也能安装（用的是 `icons/icon.svg`），只是 iPhone 主屏图标会退化成网页截图。

### 方式三：只发文件

发 `index.html` 给对方双击就能用（详见下一节）。

### 装好之后数据存哪

| 形态 | 数据位置 | 怎么搬走 |
| --- | --- | --- |
| 安卓 APK | App 自己的 WebView 存储（卸载 App 才会清） | 右上角 ⬇️ 导出 JSON |
| PWA / 网页 | 那个网址的浏览器存储 | 右上角 ⬇️ 导出 JSON |
| 本地 file:// | 该浏览器的本地文件存储 | 右上角 ⬇️ 导出 JSON |

## 本地运行 & 发给别人用

**它是纯本地运行的**：没有服务器、没有联网请求、没有第三方库，断网也能用。所有代码都在 `index.html` 里，数据存在**你自己浏览器的 localStorage** 中。

发给别人时会发生什么：

- ✅ **只需要发 `index.html` 这一个文件**，对方双击、用浏览器打开即可。
- ✅ 对方看到的是**一个全新的盒子**（自带 4 个示例愿望），看不到你的愿望；你的数据不会跟着文件走。
- ✅ 对方添加的愿望只存在他电脑上，跟你互不影响。

需要注意的几点：

| 情况 | 说明 / 怎么办 |
| --- | --- |
| **别发 `.bat`** | Gmail、微信、QQ 等常会直接拦截 `.bat` / `.exe` 附件，Windows 下载后还可能弹「已保护你的电脑」。`.bat` 只是给自己双击方便的，发给别人只发 `index.html` 就行。 |
| **让对方用 Chrome / Edge** | Chrome、Edge、Firefox 对 `file://` 打开页面的 localStorage 支持都正常。macOS / iOS 的 Safari 历史版本对 `file://` 存储限制较严，可能保存不住；用 Chrome 最稳。 |
| **数据只存在那台设备那个浏览器里** | 换电脑、换浏览器、清浏览器缓存、用无痕模式 → 数据就没了。所以做了 ⬇️ 导出 / ⬆️ 导入 JSON 备份，重要时点一下存个文件。 |
| **iPhone Safari 导出可能不下载** | 它可能把备份 JSON 直接在新标签页打开（而不是下载）。要备份建议在电脑上导出。 |
| **文件挪位置** | Chrome 下 `file://` 页面共享同一个存储域，挪文件夹不影响；Firefox 按文件路径存储，挪走可能读不到旧数据。稳妥做法也是导出备份。 |
| **不能「安装成 App」** | 浏览器只允许 `https://` 的页面安装成桌面 / 手机 App，`file://` 不行。想要 App 体验就挂到静态托管上（见下方小贴士）。 |
| **多人共用同一台电脑同一浏览器** | 会共用同一份数据（Chrome 里所有本地文件共享一个存储域）。各自用自己的电脑就没这个问题。 |
| **个别 emoji 显示成方框** | 老版本 Windows 10 缺 🪴🪄🪂 这些较新的 emoji，不影响功能。 |

想让别人用得更顺手，可以选：

1. **免费挂到网上，发个链接就行** —— 把 `index.html` 传到 GitHub Pages / Netlify Drop / Vercel / 任意静态托管，得到 `https://` 地址，对方点开就能用，还能「添加到主屏幕 / 安装为应用」。
2. **做成真正的 PWA（可离线安装）** —— 再加 `manifest.json` + `sw.js`，托管后就能像 App 一样安装、离线打开。
3. **多设备共享同一个许愿盒（比如情侣共用）** —— 纯本地做不到，需要加云同步（Supabase / 一个简单后端）。
4. **只想发文件** —— 就发 `index.html`，把上面这张表的注意事项顺手告诉对方。

## 概率是怎么算的

每个愿望有一个**权重**（正整数），真实中奖率 = 自己的权重 ÷ 所有可抽愿望权重之和。

- 想要 50% / 30% / 20%？填 `5 / 3 / 2` 就行。
- 百分比会显示在每个愿望下面，并带上稀有度标签：
  - `< 5%` 传说 · `< 15%` 史诗 · `< 35%` 稀有 · 其余普通 · 唯一一个时显示「必中」。
- 暂停的愿望（⏸）不参与抽奖，也不占权重。

## 设置里还能改

- **抽中后自动暂停该愿望**：适合「一次性心愿」（比如一次旅行），抽中就从池子里挪走。
- **抽奖音效**开关。
- **动画时长**：快 / 标准 / 慢。
- **清空全部数据**。

## 小贴士

- 数据存在本机浏览器里，**清浏览器缓存会丢**，重要的时候点一下 ⬇️ 导出备份。
- 想在手机上用：装 APK（方式一）或挂到 `https://` 后装成 PWA（方式二），详见上面「📱 做成手机 App」。
- 首次打开自带 4 个示例愿望，随时可以 🗑 删掉。

## 文件说明

```
wishbox/
├── index.html                      # 应用本体（HTML + CSS + JS 全在里面）
├── manifest.webmanifest            # PWA 清单（装到主屏用）
├── sw.js                           # Service Worker（离线缓存）
├── icons/
│   └── icon.svg                    # 图标（PNG 由 tools 脚本生成）
├── tools/
│   ├── make-icons.ps1              # 用 PowerShell 生成 PNG 图标
│   └── 生成手机图标.bat               # 双击即可
├── android/                        # 安卓工程（WebView 离线壳 → APK）
│   ├── settings.gradle / build.gradle
│   └── app/src/main/
│       ├── AndroidManifest.xml
│       ├── java/com/wishbox/app/MainActivity.java
│       └── res/…（主题、自适应图标）
├── .github/workflows/android.yml   # 推 GitHub 后自动编译 APK
├── 打开许愿盒.bat                     # Windows 双击启动网页版
└── README.md                       # 就是这份说明
```
