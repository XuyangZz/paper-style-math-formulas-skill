# paper-math

**让 AI 替你写的文档里，公式也长得像论文。**

[English](README.md) | 简体中文

`paper-math` 是一个 [Claude Code](https://claude.com/product/claude-code) 的 skill。文档、笔记、报告或证明里只要有公式，它就让 agent 用真正的 LaTeX 来写，用 xelatex 编译成 PDF，并在交付前先看一遍渲染出来的页面。公式不再写成纯文本或 Unicode，也不会把没人渲染的 `$…$` 原样丢给你。

## 要解决的问题

让 agent 推一个公式，结果通常是下面几种之一：

- 纯文本或 Unicode：

  ```text
  ∇θ J(θ) = E_{τ~pθ}[ Σ_{t=0..T} γ^t ∇θ log πθ(a_t | s_t) G_t ]
  ```

- 把 TeX 源码丢进一个根本不渲染它的地方；
- 文档编辑器只渲染一部分。Claude 的 Docs 连接器（截至 2026 年 12 月）里，只有独立成行的公式块（`latex` 代码块）才显示成公式，句子里的行内公式仍是纯文本。

同一段推导，用这个 skill 排出来是这样：

![策略梯度定理及其证明的开头，由 paper-math 排版](assets/policy-gradient-zh.png)

完整示例见 [examples/policy-gradient-zh/policy-gradient.pdf](examples/policy-gradient-zh/policy-gradient.pdf)（[源码](examples/policy-gradient-zh/policy-gradient.tex)），旁边还有一份英文版 [examples/policy-gradient-en](examples/policy-gradient-en)。

## 它做什么

1. **先选交付渠道**：

   | 交付物 | 做法 |
   | --- | --- |
   | 文档、笔记、报告、讲义、推导、证明 | 用 LaTeX 排成 PDF（公式多于一两行时的默认做法） |
   | Markdown 文件（Obsidian、GitHub、VS Code） | `$…$` 与 `$$…$$`，只写纯 TeX，不用自定义宏 |
   | Claude Docs | 只用独立成行的公式块（`latex` 代码块）；推导多的文档改出 PDF |
   | 聊天回复 | 短公式行内给出；长的做成 PDF |

2. **从模板写 LaTeX。** [`template-zh.tex`](skills/paper-math/template-zh.tex)（`ctexart`，中文或中英混排）和 [`template-en.tex`](skills/paper-math/template-en.tex)（`article`）。两份都带 amsmath 全家桶、共用一个计数器的定理/引理/定义/证明环境、几条常用宏（`\E`、`\dd`、`\argmax`、`\coloneqq` 等）和紧凑的标题块。
3. **编译并看结果。** [`build.sh`](skills/paper-math/build.sh) 调用 `latexmk -xelatex`，只打印错误和要紧的警告（行溢出、缺字形、未定义引用），把 PDF 复制到源文件旁边，并把每一页渲染成 `build/page-N.png`。agent 会打开这些图片，看到问题先修再交付。
4. **遵守论文写作习惯**：符号先定义再用，推导按 `=` 对齐、一行一步，只给被引用的公式编号，算子用正体，源码里不写 Unicode 数学符号。完整清单见 [SKILL.md](skills/paper-math/SKILL.md)。

文档没问题时 `build.sh` 的输出：

```text
== latexmk exit status: 0
== warnings ==
== result: clean
== pdf: /path/to/notes.pdf (2 pages)
/path/to/build/page-1.png
/path/to/build/page-2.png
```

## 安装

需要：

- [Claude Code](https://claude.com/product/claude-code)。
- 带 `xelatex` 和 `latexmk` 的 TeX 发行版（MacTeX、TeX Live 或 TinyTeX）。模板只用 `amsmath`、`amssymb`、`amsthm`、`bm`、`xcolor`、`hyperref`，中文模板另外需要 `ctex`。
- macOS，用来生成页面图片。图片由一个很小的 Swift 辅助程序渲染，装了 `swiftc`（Xcode Command Line Tools）就能出所有页；没有的话只能通过 `sips` 得到第 1 页。

```bash
git clone https://github.com/XuyangZz/paper-math-skill.git
mkdir -p ~/.claude/skills
cp -R paper-math-skill/skills/paper-math ~/.claude/skills/
```

然后开一个新的 Claude Code 会话，skill 会以 `paper-math` 的名字出现。检查 TeX 是否可用：

```bash
command -v latexmk xelatex
```

更新时先拉取，再复制一遍：

```bash
git -C paper-math-skill pull
rm -rf ~/.claude/skills/paper-math
cp -R paper-math-skill/skills/paper-math ~/.claude/skills/
```

## 使用

skill 靠自己的描述被触发，直接提需求就行：

> 把策略梯度定理的推导整理成一份简短的笔记。

agent 会复制模板、写 `.tex`、编译、看页面，最后交给你 `notes.pdf` 和 `notes.tex`。

想让它每次都生效，而不是等 Claude 自己判断要不要用，把下面这段加进 `~/.claude/CLAUDE.md`（中英文两版都在 [snippets/global-rule.md](snippets/global-rule.md)）：

```markdown
## 数学公式排版

只要输出里有公式推导(文档、笔记、报告、证明),按 `paper-math` skill 做:

- 用 LaTeX 写,编译成 PDF,并看渲染结果确认没问题。不要用纯文本或 Unicode 写公式。
- 含公式的文档默认出 PDF,不放进 Claude Docs(Docs 里行内公式渲染不出来),除非我明确要求。
- Markdown 文件里的公式用 `$…$` / `$$…$$`。
```

也可以自己运行编译脚本：

```bash
bash ~/.claude/skills/paper-math/build.sh notes.tex                        # 得到 notes.pdf 和 build/page-N.png
PAPER_MATH_NO_IMAGES=1 bash ~/.claude/skills/paper-math/build.sh notes.tex  # 只编译和检查
```

`build.sh doc.tex [scale] [max_pages]` 可以指定图片缩放（默认 2）和最多渲染的页数（默认 6）。

## 自定义

- **纸张。** 模板默认 A4，要用 US Letter 就把 `a4paper` 改成 `letterpaper`。
- **宏。** 改模板开头的 “math macros” 一段，名字取短并保持一致。
- **额外的宏包。** 先用 `kpsewhich 包名.sty` 确认已安装。模板刻意避开了精简版 TeX Live 可能没有的包（比如 `mathtools`），所以 `\coloneqq` 是手工定义的。
- **为什么用 xelatex。** 中文要靠它加 `ctex`；英文文档也能用它编译。

## 仓库内容

```text
skills/paper-math/    skill 本体：SKILL.md、build.sh、pdf2png.swift、template-en.tex、template-zh.tex
examples/             策略梯度定理的推导，中英文各一份（.tex 和 PDF）
tests/selftest.sh     编译两份模板和两份示例，并检查故意写坏的文件会被报出来
snippets/             可选的全局规则（放进 CLAUDE.md）
assets/               本 README 用到的图片
```

## 测试范围

已测试：macOS 上的 Claude Code，TinyTeX（TeX Live 2026，latexmk 4.89）。`bash tests/selftest.sh` 会编译两份模板和两份示例（均无警告），检查故意写坏的文件被正确报出，并检查页面图片能生成。

未测试：Linux、Windows、Claude Code 以外的 agent，以及通过 pandoc 输出 Word。`SKILL.md` 用的是通用的 Agent Skills 目录结构，也许能在别处加载，但我没有试过。中文模板依赖 `ctex` 自动选用 macOS 自带的宋体、黑体和楷体。

构建检查的是排版，不是数学。agent 仍可能推错某一步，证明还是要自己读一遍。

## 相关项目

[amelieloher/math-paper-skills](https://github.com/amelieloher/math-paper-skills) 提供用 LaTeX 写研究型数学内容的 agent skills，侧重写论文；`paper-math` 关心的是 agent 交给你的文档里，公式能不能排对、排好看。

## 许可证

[MIT](LICENSE) © 2026 XuyangZz
