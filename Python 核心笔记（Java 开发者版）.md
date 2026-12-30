# 从 Java 到 Python ｜ 尚硅谷 2024 第 1～11 章精编

面向有 Java 项目经验的开发者。Python 代码块仅用标准库，可在 Python 3.10+ 单独运行。默认模式下 `assert` 检查预期结果，`-O` 会移除这些检查。业务校验与必要操作应独立执行。

**阅读路线**　先读 2.1 名称绑定、6.1 容器、8.1 参数，再用 10.4 的 CSV 案例串起转换、异常与文件读写。

**附录速查**　[A 代码模板](#app-a) · [B 常用 API](#app-b) · [C 易错点排查](#app-c) · [D Java 写法对照](#app-d) · [E 项目案例](#app-e)

**应用导航**　[Python 常用来做什么](#python-uses) · [爬虫实战：采集分页文章并导出 CSV](#crawler)

**配套材料**　[尚硅谷旧课](./01-尚硅谷-代码-笔记/) · [Python 入门笔记](./python%20入门/pyhon入门.md) · [原始练习源码](./python%20入门/code/)

## 1　初识 Python ｜ 先确认解释器

### 1.1　解释器、脚本和运行环境

解释器执行程序，脚本是可直接运行的源码文件。虚拟环境为项目隔离解释器入口与包安装目录。

| 命令语法 | 执行规则 | 适用场景 |
|---|---|---|
| `python` | 进入交互式解释器，逐条执行输入 | 临时验证 `7 // 3` |
| `python app.py` | 按文件路径执行脚本，顶层语句从上到下运行 | 单文件程序 |
| `python -m 包名.模块名` | 按模块搜索路径定位入口并执行 | 在项目根目录运行包内模块 |
| `python -c "代码"` | 执行一段命令行传入的源码 | 打印环境信息 |

CPython 通常先编译源码为字节码再执行。导入时可能把字节码缓存到 `__pycache__`。

### 1.2　创建隔离环境与安装依赖

在 Windows 项目根目录执行以下 PowerShell 命令。直接指定虚拟环境的解释器，可以省去激活步骤。

```powershell
python --version
python -m venv .venv
.\.venv\Scripts\python.exe -c "import sys, pathlib; print(sys.executable, pathlib.Path.cwd())"
.\.venv\Scripts\python.exe -m pip list
```

- 虚拟环境直接安装依赖用 `.\.venv\Scripts\python.exe -m pip install -r requirements.txt`，排错见 1.6。
- REPL 适合验证表达式，脚本适合重复运行。Notebook 会保留之前执行过的变量，验证时重启内核并顺序运行。
- 用冒号和缩进表示代码块，通常每层 4 个空格。`#` 写注释。三引号创建字符串，放在模块、类或函数体开头可作为文档字符串，通过 `help(fn)` 或 `fn.__doc__` 查看。
- 处理用户输入时按目标类型解析，避免用 `eval` 执行输入内容。

### 1.3　缩进、注释与文档字符串

冒号后用缩进划分代码块，通常每层 4 个空格。同级对齐，减少缩进表示退出当前块。

```python
def welcome(name):
    """生成欢迎语，空名字按访客处理。"""
    if not name:
        name = "访客"          # 仅在条件成立时执行
    return f"你好，{name}"     # 两条路径都会执行

assert welcome("") == "你好，访客"
assert welcome("小林") == "你好，小林"
assert "欢迎语" in welcome.__doc__
```

若把 return 再缩进一级，它就属于 if。传入非空名字时函数会执行到末尾，隐式返回 None。这类错误语法完全合法，需要用不同分支的测试发现。

### 1.4　标准输入、标准输出与格式化

| 语法 | 执行规则与返回值 |
|---|---|
| `input("提示文字")` | 显示提示，读取一行，去掉末尾换行后返回 str。直接回车得到空字符串，遇到输入流结束抛 `EOFError` |
| `print(*values, sep=" ", end="\n", file=流)` | 把各值转成文本，用 sep 连接并追加 end，默认写到标准输出，返回 None |
| `f"{表达式:格式说明}"` | 先对表达式求值，再格式化，返回新字符串。`.2f` 保留两位小数，`04d` 将整数用零补到至少四位 |

`print(f"{3:04d}", "件", sep="", end="。")` 输出“0003件。”。需要保存文本时直接用 f 字符串，print 返回 None。

### 1.5　Windows 命令行与环境变量

PATH 用于找程序，`sys.path` 用于找模块。

| 排查的问题 | PowerShell 写法 | 如何读结果 |
|---|---|---|
| 当前目录下有什么文件？ | `Get-Location`、`Get-ChildItem -Force` | 对应 CMD 的 `cd`、`dir /a` |
| 如何进入带空格的目录？ | `Set-Location -LiteralPath '.\python 入门'` | 单引号保留路径中的空格，`..` 表示上级目录 |
| 输入 python 会启动谁？ | `Get-Command python -All` | 检查命令解析结果，再用 `sys.executable` 确认实际进程 |
| 系统从哪些目录找可执行文件？ | `$env:Path -split ';'` | Windows 的 PATH 通常用分号分隔，目录顺序影响查找 |
| Python 从哪里找模块？ | `python -c "import sys; print(sys.path)"` | 导入查找位置与可执行文件搜索路径用途不同 |

**环境变量**是进程可读取的键值配置。子进程通常继承启动时父进程的环境。导入 `os` 后，`os.environ.get("DATA_DIR", "data")` 在变量缺失时返回默认目录。

相对路径从当前工作目录解析。脚本旁的文件用 `Path(__file__).resolve().parent / "data.csv"`。

### 1.6　排错技巧 · 在出错的进程里检查环境

| 现象 | 先检查什么 |
|---|---|
| 终端能导入，IDE 报缺包 | 比较两边的 `sys.executable`，再用报错环境的解释器执行 `-m pip show 分发包名`。裸用 pip 可能指向另一套环境 |
| 明明写了保存操作，优化运行时却没有文件 | `assert save(data)` 在 `python -O` 下整句可能被移除。把调用单独写为 `ok = save(data)`，失败时显式抛异常 |
| `TypeError: 'list' object is not callable` | 若出错行是 `list(items)`，检查前面是否写了 `list = []`。变量改成 `rows` 等业务名称，交互环境还要清除旧绑定 |

调试文本时用 `print(f"{raw=!r}")` 同时显示变量名和带引号的值，能分辨 `None`、`"None"`、空串和尾部换行。避免直接打印含口令或个人信息的原始数据。

<a id="python-uses"></a>

### 1.7　Python 常见用途与选型

点击案例跳转到代码。最后一列是可选扩展，示例本身无需第三方依赖。

| 用途与实战案例 | 常用 API 与作用 | 可选第三方工具 |
|---|---|---|
| 自动化办公 · [E.6 按月打包部门报表](#office-zip) | `Path.glob` 匹配文件，`ZipFile.write` 保留相对路径 | openpyxl 的 `load_workbook`、`iter_rows` 读取 Excel |
| 爬虫与数据采集 · [E.5 分页文章索引](#crawler) | `urlopen` 取页，`HTMLParser.feed` 解析，`urljoin` 补全链接 | requests、Beautiful Soup、Scrapy |
| 后端服务 · [E.7 查询订单状态](#order-api) | `environ.get` 读取请求，`json.dumps` 编码响应，`start_response` 设置状态和响应头 | FastAPI 的 `@app.get`、`HTTPException` |
| 数据处理 · [10.4 流式计算 CSV 平均分](#csv-average) | `csv.DictReader` 按列名取值，`int` 转换，`reader.line_num` 定位错误行 | pandas 的 `read_csv`、`to_numeric` |
| 数据分析与可视化 · [E.8 每日销量趋势图](#sales-chart) | `Counter` 按日计数，`timedelta` 补齐日期，`max` 确定绘图比例 | pandas 的 `groupby`、Matplotlib 的 `bar` |
| 自动化测试 · [A.6 成绩校验回归测试](#score-tests) | `subTest` 分组验证，`assertEqual` 检查结果，`assertRaisesRegex` 核对异常 | pytest 的 `mark.parametrize`、`raises` |
| 运维与批处理 · [E.3 并发统计文件行数](#file-pool) | `ThreadPoolExecutor.map` 分发任务，`sum` 汇总 | psutil 的 `disk_usage`、`virtual_memory` 监控资源 |
| 图像处理与机器学习 · [E.9 灰度图块分类](#image-classifier) | `fmean` 提取亮度特征，`min(key=...)` 找最近的类别中心 | OpenCV 的 `imread`、`cvtColor`，scikit-learn 的 `NearestCentroid` |

**选型技巧**　已有 JSON 接口优先用 E.1，只有 HTML 列表再看 E.5。表格数据交换用 CSV，涉及 Excel 样式或公式时再考虑 openpyxl。

## 2　变量与简单类型 ｜ 名称绑定到对象

### 2.1　变量、对象与类型标注

**变量**是指向对象的名字，**对象**有身份、类型和值。类型决定对象支持哪些操作，可变性决定对象创建后能否原地改变其内容。

| 语法 | 含义 | 示例 |
|---|---|---|
| `名字 = 表达式` | 计算右侧并建立或替换绑定 | `user_id = 42` |
| `名字: 类型 = 初始值` | 添加类型标注并赋值 | `user_id: int = 42` |
| `名字: 类型` | 仅标注，尚未绑定值时直接读取会报错 | `nickname: str` |
| `type(x)`、`isinstance(x, T)` | 分别获取实际类型、检查是否属于指定类型或其子类 | `isinstance(3, (int, float))` 返回 True |

名字区分大小写，不能以数字开头或使用保留关键字。变量和函数用 `snake_case`，类用 `PascalCase`，常量用 `MAX_SIZE`，大写不限制赋值。

Java 的 var 仍有静态类型。Python 名称可重新绑定其他类型的对象。类型标注主要供静态检查，不会自动转换输入或校验实参。

```python
a = [1]
b = a
b.append(2)
assert a == [1, 2] and a is b
b = [1, 2]
assert a == b and a is not b
del b
assert a == [1, 2]
```

`b.append` 修改共享对象，`b = ...` 只改变 b 的绑定，`del b` 移除这个名字。函数传参也遵循同一规则。不要依赖小整数缓存或字符串驻留来判断值相等。

| 类型 | 工程上容易忽略的行为 |
|---|---|
| `int` | 整数精度受可用内存限制。`int("ff", 16)` 得 255，`hex(255)` 得 `'0xff'` |
| `float` | 二进制浮点有表示误差。近似比较用 `math.isclose`，接近零时考虑 `abs_tol` |
| `bool` | `isinstance(True, int)` 为真。只接受内置整数时可用 `type(x) is int` |
| `None` | 表示无值，判断用 `is None`。`int \| None` 表示允许空值，省略参数还需要默认值 |
| `str` / `bytes` | 文本和字节分开。`"中".encode("utf-8")` 得 3 个字节，反向用 `data.decode("utf-8")` |

### 2.2　类型转换与数值边界

转换函数返回目标类型的值，原变量仍绑定原对象。

| 语法 | 结果 | 易错点 |
|---|---|---|
| `int("-12")`、`int(-2.9)` | -12、-2 | 浮点转整数向零截断。`int("2.9")` 会抛 ValueError |
| `float("1.5e2")` | 150.0 | 支持科学计数法 |
| `str(12)`、`bool("0")` | `"12"`、True | bool 做真值判断，不解析业务上的真假字符串 |
| `bin(10)`、`oct(10)`、`hex(10)` | `"0b1010"`、`"0o12"`、`"0xa"` | 返回带前缀的字符串，`int("0xa", 0)` 可按前缀还原 |

`int(-2.9)` 向零截断得到 -2，`math.floor(-2.9)` 向下取整得到 -3，`math.ceil(-2.9)` 向上取整得到 -2。

### 2.3　金额计算与舍入规则

用十进制字符串构造金额，类似 Java 的 BigDecimal。下面比较两种中点舍入规则。

```python
from decimal import Decimal, ROUND_HALF_UP

amount = Decimal("2.345")
cent = Decimal("0.01")
assert amount.quantize(cent, rounding=ROUND_HALF_UP) == Decimal("2.35")
assert round(amount, 2) == Decimal("2.34")  # 默认十进制上下文取偶

```

`ROUND_HALF_UP` 恰好遇到中点时向远离零的方向舍入。`Decimal(0.1)` 会带入浮点误差。业务舍入用 `quantize` 明确指定，`:.2f` 只负责显示。

### 2.4　字符串、切片与编码

str 是不可变的 Unicode 码点序列。索引按码点计数，区别于 Java 的 UTF-16 代码单元。单个字符仍是 str。

| 语法 | 执行规则 | 示例结果 |
|---|---|---|
| `s[i]` | 从 0 起算，负数从末尾倒数 | `"Python"[-2]` → `"o"` |
| `s[start:stop:step]` | 包含起点，排除终点。步长可为负，不能为零 | `"Python"[1:5:2]` → `"yh"` |
| `s.split(sep, maxsplit)` | 按分隔符最多拆分指定次数，返回列表 | `"a=b=c".split("=", 1)` → `["a", "b=c"]` |
| `sep.join(parts)` | 在字符串元素之间插入分隔符，返回字符串 | `"-".join(["a", "b"])` → `"a-b"` |
| `s.replace(old, new)` | 返回替换后的文本，原值不变 | `"aa".replace("a", "b")` → `"bb"` |
| `s.encode(编码)`、`data.decode(编码)` | 文本编码成字节，字节按对应编码解码成文本 | UTF-8 下 `"中文"` 长度为 2，编码后长度为 6 |

### 2.5　拆分文本与解包

```python
line = "  name=小林,Python,Java  "
key, sep, value = line.strip().partition("=")
assert sep and key == "name"
name, *skills = value.split(",")
assert "/".join(skills) == "Python/Java"
assert name == "小林" and skills == ["Python", "Java"]

```

索引越界抛 IndexError，切片自动截断。`split()` 合并空白，`split(",")` 保留空字段。查找失败时 `find` 返回 -1，`index` 抛 ValueError。`partition` 找不到分隔符时返回 `(原串, "", "")`。

### 2.6　字面量、对象身份与进制

`123`、`0xff`、`"abc"` 都是字面量。`id(x)` 在对象存活期间唯一且稳定，回收后可能被复用。

1 字节等于 8 位，1 位十六进制数对应 4 个二进制位。Unicode 定义码点，UTF-8 将码点编码为字节。

```python
assert 0b1111_1111 == 0o377 == 255 == 0xff
assert f"{10:08b}" == "00001010"
assert f"{255:02X}" == "FF"
assert ord("中") == 0x4E2D and chr(0x4E2D) == "中"
assert "中".encode("utf-8").hex() == "e4b8ad"
```

数字可用下划线分组，如 `1_000_000`。复数 `z = 3 + 4j` 的实部为 3，虚部为 4，`abs(z)` 为 5。按模排序用 `key=abs`。

### 2.7　读懂旧式字符串格式与常用数值函数

| 写法 | 语义与边界 |
|---|---|
| `"\n"`、`"\t"`、`"\\"` | 一个换行、一个制表符、一个反斜杠。`r"\n"` 保留两个普通字符 |
| `"%s 得分 %.2f" % (name, score)` | 按位置填入文本和浮点数，`%d` 格式化整数，`%%` 输出百分号 |
| `"%6.3s" % "abcdef"` | 最多取 3 个字符，字段至少宽 6，得到 `"   abc"` |
| `"{:>6}".format(name)`、`f"{name:>6}"` | 右对齐，`<` 左对齐，`^` 居中 |
| `s.lower()`、`s.upper()`、`s.casefold()` | 返回新字符串。忽略大小写比较可用 casefold |
| `s.isupper()`、`s.islower()` | 至少有一个有大小写的字符，且这些字符全符合条件。`"A1".isupper()` 为真 |
| `abs(x)`、`math.sqrt(x)` | 绝对值、实数平方根。负数传给 sqrt 抛 ValueError |

`pow(2, 5)` 返回整数 32，`math.pow(2, 5)` 返回浮点数 32.0。避免 `from math import *` 遮住内置 pow。

### 2.8　输入转换 · 能转换不代表符合业务规则

| 容易误写 | 实际行为 | 推荐写法 |
|---|---|---|
| `bool("false")` 解析开关 | 非空字符串为真 | 用 `strip().casefold()` 规范化，再显式匹配允许的值 |
| `s.isdigit()` 判断能否转整数 | `"-3"` 返回假，`"²"` 返回真但无法直接转成 int | 允许 Python 整数格式时直接 `int(s)` 并捕获 ValueError。若只允许 ASCII 数字，用 `s.isascii() and s.isdecimal()` |
| `float(text)` 成功就接受数据 | `"nan"`、`"inf"` 也能转换 | 金额、测量值等要求有限数时先用 `math.isfinite(value)` 校验 |
| `s.rstrip(".csv")` 删除扩展名 | 参数是字符集合，`"class.csv"` 会被裁成 `"cla"` | 精确移除后缀用 `s.removesuffix(".csv")` |

```python
def parse_switch(raw: str) -> bool:
    key = raw.strip().casefold()
    if key in {"true", "1"}:
        return True
    if key in {"false", "0"}:
        return False
    raise ValueError("开关只接受 true、false、1 或 0")

assert parse_switch(" TRUE ") is True
assert parse_switch("0") is False
```

与 Java 的 `Boolean.parseBoolean` 对照，这个函数把未识别的值当作配置错误，避免拼写错误悄悄关闭功能。

## 3　运算符与表达式 ｜ 语法、求值顺序与返回值

`total = price * count + fee` 先计算右侧表达式，再将结果绑定给 total。price 和 count 是乘法的操作数。

### 3.1　算术运算符

| 语法 | 含义 | 示例与结果 |
|---|---|---|
| `+x`、`-x` | 一元正号、负号，只作用于一个操作数 | `-(-3)` → `3` |
| `a + b`、`a - b` | 加法、减法 | `7 + 2` → `9`，`7 - 2` → `5` |
| `a * b` | 数值相乘，也可将序列重复整数次 | `7 * 2` → `14`，`"ab" * 2` → `"abab"` |
| `a / b` | 普通除法，两个整数相除也得到浮点数 | `6 / 3` → `2.0` |
| `a // b` | 向下取整除法，商向负无穷方向取整 | `7 // 3` → `2`，`-7 // 3` → `-3` |
| `a % b` | 取余，整数运算中非零余数与除数同号 | `7 % 3` → `1`，`-7 % 3` → `2` |
| `a ** b` | 幂运算，a 的 b 次方 | `2 ** 3` → `8`，`2 ** -1` → `0.5` |

Java 整数除法向零截断。Python 的 `-7 // 3` 向下取整得 -3，余数为 2，满足 `-7 == (-3) * 3 + 2`。

```python
assert divmod(-7, 3) == (-3, 2)     # 同时取商和余数
assert 7 // 2.0 == 3.0              # 向下取整，结果仍是 float
items, page_size = 21, 10
pages = (items + page_size - 1) // page_size
assert pages == 3
```

对内置整数和浮点数，`/`、`//`、`%` 的除数为零都会抛出 `ZeroDivisionError`。Python 中 `//` 用于整除，单行注释用 `#`。

### 3.2　赋值语句与赋值表达式

| 语法 | 执行规则 | 示例 |
|---|---|---|
| `目标 = 表达式` | 先计算右侧，再赋给左侧的变量、属性或下标位置 | `count = 1`、`row["score"] = 90` |
| `a = b = 表达式` | 右侧只求值一次，两个名字绑定同一对象 | `a = b = []` 会共享列表 |
| `a, b = x, y` | 先求出右侧各值，再按位置解包赋值 | `a, b = b, a` 交换两个值 |
| `a += b` | 对 a 做加法或原地更新，再将结果写回 a | `count += 1` 自增 1 |
| `(名字 := 表达式)` | 把结果绑定给名字，同时让表达式返回这个结果 | `if (n := len(rows)) > 0:` |

常见的增强赋值还有 `-=`、`*=`、`/=`、`//=`、`%=`、`**=`。Python 没有 Java 的 `i++` 和 `i--`。`++i` 会被解析成两次一元正号，整数 i 的值不会改变。

**`+=` 与 `a = a + b` 有什么区别？** 增强赋值只求值一次左侧目标，并且可能原地修改对象。以列表为例，观察另一个引用能否看到变化。

```python
a = [1]
alias = a
a += [2]                    # 原地扩展列表
assert alias == [1, 2] and alias is a
a = a + [3]                 # 拼接产生新列表，再让 a 指向它
assert a == [1, 2, 3] and alias == [1, 2]

rows = ["甲", "乙"]
if (n := len(rows)) > 0:
    assert n == 2
```

`:=`（海象运算符）左边只能是名字。`if n := len(rows) > 0:` 将比较结果赋给 n，空列表得到 False。要保留长度，写 `if (n := len(rows)) > 0:`。

### 3.3　比较运算符与身份运算符

| 语法 | 判断内容 | Java 对照 |
|---|---|---|
| `a == b`、`a != b` | 两个值是否相等、是否不等 | 对象的值比较可类比 `equals` |
| `a < b`、`a <= b`、`a > b`、`a >= b` | 小于、小于等于、大于、大于等于 | 与 Java 数值比较写法相同 |
| `a is b`、`a is not b` | 两个名字是否指向同一对象、是否指向不同对象 | 类似 Java 对象引用的 `==`、`!=` |

- **链式比较**。`low <= x < high` 相当于 `low <= x and x < high`，但中间的 x 只求值一次。第一段为假时，后一段跳过。数学区间左闭右开可直接这样写。
- `"10" < "2"` 按字典序为真。`"3" == 3` 为假，而 `"3" < 3` 抛 TypeError。
- **判断空值**。写 `x is None` 或 `x is not None`。比较数字和字符串的值用 `==`，避免用 `is` 猜测对象是否被复用。

### 3.4　逻辑运算符与真值

在 `if`、`while` 和逻辑表达式中，Python 会判断对象的真值。内置对象中，`False`、`None`、数值零、空字符串和空容器都为假。`"False"`、`"0"`、`[False]` 都非空，因此都为真。

| Python 语法 | Java 近似写法 | 求值过程与返回值 |
|---|---|---|
| `not a` | `!a` | a 为真返回 False，否则返回 True |
| `a and b` | `a && b` | a 为假就返回 a，否则计算并返回 b |
| `a or b` | `a \|\| b` | a 为真就返回 a，否则计算并返回 b |

Java 的逻辑与、逻辑或返回布尔值。Python 的 `and`、`or` **返回最后实际求值的操作数**，可能是数字、字符串或其他对象。能从左侧决定结果时会跳过右侧，这叫短路求值。

```python
assert (0 and 1 / 0) == 0       # 左侧为假，右侧不会执行
assert ("ok" and 42) == 42
assert ("" or "匿名") == "匿名"
assert ("0" or "匿名") == "0"
assert not []                   # 空列表为假，取反得到 True
```

### 3.5　条件表达式 ｜ 根据条件选一个值

**语法**　`条件成立时的值 if 条件 else 条件不成立时的值`

对应 Java 的 `条件 ? 值1 : 值2`。Python 虽然把条件放在中间，执行时仍然先判断条件，再计算被选中的那一支。作为表达式，它可以直接用于赋值或 return。

`timeout = 0` 时，`timeout or 30` 会得到 30。若 0 表示不等待，写 `30 if timeout is None else timeout`。字典字段缺失的处理见 4.4。

### 3.6　成员运算符 ｜ 判断是否包含

**语法**　`元素 in 容器` 判断存在，`元素 not in 容器` 判断不存在，结果均为布尔值。注意把待查元素写在左边。

`"Py" in "Python"` 查子串，`"Py" in ["Python"]` 查完整元素，前者真、后者假。`name in scores` 默认查键，查值用 `90 in scores.values()`，查键值对用 `(name, 90) in scores.items()`。

列表和元组通常逐项比较。集合和字典按哈希查元素或键，适合频繁判断成员是否存在。对迭代器执行 `in` 会消耗已经检查过的元素，详见第 5 节。

### 3.7　位运算符 ｜ 按二进制位计算

以整数 `a = 0b1100`（12）、`b = 0b1010`（10）为例，前缀 `0b` 表示二进制。下表按位对齐，便于看清每一位如何变化。

| 语法 | 逐位规则 | 结果 |
|---|---|---|
| `a & b` | 按位与，两位都是 1 才为 1 | `0b1000`（8） |
| `a \| b` | 按位或，至少一位为 1 就为 1 | `0b1110`（14） |
| `a ^ b` | 按位异或，两位不同才为 1 | `0b0110`（6） |
| `~a` | 按位取反，整数满足 `~a == -a - 1` | `-13` |
| `a << n` | 左移 n 位，相当于乘以 `2 ** n` | `a << 1` 得 24 |
| `a >> n` | 右移 n 位，相当于向下整除 `2 ** n` | `a >> 1` 得 6 |

Python 整数没有固定的 32 位或 64 位宽度。若只想看低 4 位取反的结果，可用 `(~a) & 0b1111`，得到 `0b0011`。位运算符 `&`、`|` 会计算两边的操作数，不能替代 `and`、`or` 的短路行为。

**案例 · 用一个整数记录多个显示选项**。每个选项占一位，组合后可独立开启、检查、切换和关闭。

```python
LINE_NUMBERS = 1 << 0    # 001
WORD_WRAP = 1 << 1       # 010
DARK_MODE = 1 << 2       # 100

flags = LINE_NUMBERS | DARK_MODE     # 101，同时开启两项
assert (flags & DARK_MODE) != 0      # 检查是否开启
flags |= WORD_WRAP                   # 111，开启自动换行
flags ^= DARK_MODE                   # 011，切换深色模式
flags &= ~LINE_NUMBERS               # 010，关闭行号
assert flags == WORD_WRAP
```

### 3.8　运算符优先级 ｜ 如何读懂混合表达式

下表按优先级从高到低排列，覆盖本节常用写法。同一行通常从左向右结合，幂和条件表达式从右向左结合，比较运算支持连续书写。

| 从高到低 | 运算符 |
|---|---|
| 分组、调用、下标、属性 | `(表达式)`、`f()`、`a[i]`、`obj.attr` |
| 幂 | `**` |
| 一元正负号、按位取反 | `+x`、`-x`、`~x` |
| 乘除、整除、取余 | `*`、`/`、`//`、`%` |
| 加减 | `+`、`-` |
| 移位 | `<<`、`>>` |
| 按位与 | `&` |
| 按位异或 | `^` |
| 按位或 | `\|` |
| 比较、成员、身份 | `<`、`<=`、`>`、`>=`、`==`、`!=`、`in`、`not in`、`is`、`is not` |
| 逻辑非 | `not` |
| 逻辑与 | `and` |
| 逻辑或 | `or` |
| 条件表达式 | `x if condition else y` |
| 赋值表达式 | `:=` |

```python
assert 2 + 3 * 4 == 14
assert 2 ** 3 ** 2 == 512       # 2 ** (3 ** 2)
assert -2 ** 2 == -4            # -(2 ** 2)
assert (-2) ** 2 == 4
assert 2 ** -2 == 0.25          # 幂的右侧允许直接写负指数
assert (True or False and False) is True
```

`not disabled and valid or admin` 允许禁用的管理员通过。若禁用规则适用于所有人，写 `not disabled and (valid or admin)`。

### 3.9　表达式排错 · 先按解释器的顺序加括号

| 容易误写 | 实际含义 | 想表达的条件 |
|---|---|---|
| `status == "NEW" or "DONE"` | `(status == "NEW") or "DONE"`，作为条件永远为真 | `status in {"NEW", "DONE"}` |
| `x != 1 or x != 2` | 对普通整数至少有一项成立 | 排除这两个数用 `x not in (1, 2)` |
| `a != b != c` | 只比较相邻两对，允许 a 等于 c | 三个可哈希值两两不同用 `len({a, b, c}) == 3` |
| `0 < x & x < 10` | 等价于 `0 < (x & x) < 10`，浮点数还会报错 | 区间写 `0 < x < 10`。组合独立条件用 `and` |

还有一个常被漏看的符号是逗号。`enabled = False,` 创建单元素元组 `(False,)`，它作为条件为真。多行赋值或 return 后出现意外元组时，先看行尾。

## 4　条件判断 ｜ 区间与模式匹配

### 4.1　单分支、双分支与多分支

**条件判断**根据表达式的真值决定执行哪个代码块。每个分支头以冒号结尾，属于同一组的 if、elif、else 对齐。Python 允许直接用容器作条件，空容器为假，Java 的 if 条件则需要布尔值。

| 语法结构 | 执行规则 | 适合场景 |
|---|---|---|
| `if 条件:` | 真时进入，假时跳过 | 输入不合法就提前返回 |
| `if 条件:` 搭配 `else:` | 两条路径必走其一 | 及格或未及格 |
| `if 条件1:` 后跟若干 `elif 条件2:` | 从上到下判断，首次命中后跳过后续条件，可用 else 兜底 | 互斥的区间分级 |
| 分支内再写 `if` | 只有进入外层代码块，才判断内层条件 | 先确认记录存在，再检查字段 |

多个独立 if 可以同时命中。需要互斥时用 elif。

### 4.2　案例 · 成绩分级和边界测试

```python
def grade(score):
    if type(score) is not int or not 0 <= score <= 100:
        raise ValueError("成绩必须是 0～100 的整数")

    if score >= 90:
        return "优秀"
    elif score >= 60:
        return "及格"
    else:
        return "未及格"

assert [grade(x) for x in (0, 59, 60, 89, 90, 100)] == [
    "未及格", "未及格", "及格", "及格", "优秀", "优秀"
]
```

90 分同时满足两个下限，必须先判断较高的一档。`type(score) is int` 还排除了布尔值，见 2.1。

### 4.3　结构化模式匹配

`match` 对目标求值一次，按顺序尝试各个 case。模式匹配后才计算可选的 if 守卫。首个成功分支执行后退出，全部落空时跳过。

| 模式语法 | 作用 |
|---|---|
| `case 200:` | 匹配字面量 |
| `case 400 \| 404:` | 任一备选模式匹配即可 |
| `case [x, y]:` | 解构两个元素的序列，例如列表或元组。字符串不按这种方式匹配 |
| `case {"id": uid}:` | 要求存在 id 键，将对应值绑定给 uid |
| `case _:` | 通配且不绑定，通常放最后 |

**案例 · 解构请求**。字典模式默认允许额外字段，首个匹配分支结束后自动退出。

```python
def classify(event):
    match event:
        case {"type": "score", "value": int(n)} if type(n) is int and 0 <= n <= 100:
            return "及格" if n >= 60 else "未及格"
        case {"type": "score"}:
            return "成绩无效"
        case _:
            return "未知事件"

assert classify({"type": "score", "value": 60}) == "及格"
assert classify({"type": "score", "value": True}) == "成绩无效"
```

`case name:` 会捕获值并绑定到 name。匹配常量可用字面量或 `Status.OK` 之类的限定名。上例额外检查类型是为了排除布尔值。

### 4.4　条件判断 · 用提前返回区分缺失、空值和零

接口更新时，字段缺失可以表示“保持原值”，显式传 None 表示“清除”，0 则是有效输入。`if not payload.get("limit")` 会把三种情况混在一起。

```python
def update_limit(current: int | None, payload: dict) -> int | None:
    if "limit" not in payload:
        return current
    value = payload["limit"]
    if value is None:
        return None
    if type(value) is not int or value < 0:
        raise ValueError("limit 必须是非负整数或 None")
    return value

assert update_limit(10, {}) == 10
assert update_limit(10, {"limit": None}) is None
assert update_limit(10, {"limit": 0}) == 0
```

先处理无需继续计算的分支，主路径就能保持低缩进。最后一条判断利用短路求值，在类型不符时跳过大小比较，也避免把 False 当成整数 0。

## 5　循环 ｜ 先想清楚怎样结束

### 5.1　循环的执行过程

while 每轮先检查条件，for 每轮先取下一项。两者都可能执行零次。

| 语法 | 执行规则 | Java 对照 |
|---|---|---|
| `while 条件:` | 条件为真时进入循环体，执行完回到条件处 | `while (condition)` |
| `for 变量 in 可迭代对象:` | 依次取值并绑定给变量，耗尽时结束 | 增强 for |
| `for i in range(start, stop, step):` | 从 start 开始按 step 前进，永远排除 stop | 计数型 for |
| `for i, x in enumerate(xs, start=1):` | 每轮将序号和元素解包，start 只改变编号 | 省去手动维护计数器 |

```python
remaining = 23
batches = []
while remaining > 0:
    size = min(10, remaining)
    batches.append(size)
    remaining -= size
assert batches == [10, 10, 3]
assert list(enumerate(batches, start=1)) == [(1, 10), (2, 10), (3, 3)]
assert list(range(5, 0)) == []       # 默认步长为正，无法向下走
assert list(range(5, 0, -2)) == [5, 3, 1]
```

### 5.2　遍历多个序列与控制循环

- 并行遍历用 `zip(names, scores)`，默认截到最短。加上 `strict=True` 后，迭代遇到长度不一致就会抛出 ValueError。
- `range` 是可重复遍历的紧凑序列，保存起点、终点和步长，无需提前生成全部整数。
- `break` 退出最近一层循环，`continue` 进入下一轮，`pass` 只占位。`for/while` 的 `else` 在正常耗尽或条件变假时执行，零轮也算。`break`、函数返回或异常离开都会跳过它。

```python
def first_failed(names, scores):
    for name, score in zip(names, scores, strict=True):
        if score is None:
            continue                 # 缺考，跳过本轮剩余语句
        if score < 60:
            break                    # 找到第一位，退出循环
    else:
        return "无人不及格"
    return name

assert first_failed(["甲", "乙", "丙"], [None, 59, 40]) == "乙"
assert first_failed([], []) == "无人不及格"
```

循环 else 表示“未被 break 打断”。提前退出时 `zip(strict=True)` 可能尚未发现长度差异，必须预检时先比较两个列表的长度。

### 5.3　可迭代对象、迭代器与生成器

| 概念 | 语法与返回值 | 生命周期 |
|---|---|---|
| 可迭代对象 | `iter(xs)` 获取迭代器 | 列表每次都可创建新迭代器 |
| 迭代器 | `next(it, default)` 取下一项，耗尽后返回给定默认值 | `iter(it)` 返回它自身，当前位置不会重置 |
| 生成器 | `yield 值` 暂停并交出一个值，`(表达式 for x in xs)` 创建生成器表达式 | 是一种迭代器，继续取值才恢复执行 |

类似 Java 的 Iterable 和 Iterator。`next(it)` 耗尽时抛 StopIteration，for 自动处理。生成器首次取值时才执行函数体，暂停后保留局部状态。

```python
def factorials(n):
    product = 1
    for i in range(1, n + 1):
        product *= i
        yield product

it = factorials(4)
first = next(it)
rest = list(it)
assert (first, rest) == (1, [2, 6, 24])
assert list(it) == []

```

已耗尽的生成器再次遍历得到空结果。要复用数据，可重新创建生成器，或在数据量可控时转成列表。

嵌套循环的执行顺序见 6.7。

### 5.4　遍历陷阱 · 漏删元素和重复消费

**边遍历边删除**会使后面的元素向前移动，迭代器仍继续向后走。例如对 `[0, 0, 1]` 逐项执行 `if x == 0: xs.remove(x)`，第二个零就会被跳过。需要保留原列表身份时，用切片一次替换内容。

```python
xs = [0, 0, 1, 2]
alias = xs
xs[:] = [x for x in xs if x != 0]
assert alias is xs and alias == [1, 2]

it = iter([10, 20, 30])
found = 20 in it
rest = list(it)
assert found and rest == [30]   # 成员测试已消费到 20

```

- 不需要保留旧引用时，直接赋给新变量即可。对字典批量删键，可遍历 `list(d)` 或用字典推导式构造结果。
- 找首个匹配项用 `next((x for x in xs if 条件), None)`。只判断存在性用 `any(...)`，无需先建完整列表。两者都可能提前结束，别依赖它们执行所有元素的副作用。

## 6　组合数据类型 ｜ 按访问方式选容器

### 6.1　序列、映射与集合

选容器时先确定用位置还是键访问，再考虑顺序、重复值和可变性。

| 类型 | 常见用途 | 操作与边界 |
|---|---|---|
| `list` | 类似 ArrayList，可变序列 | 按位置读写，允许重复 |
| `tuple` | 固定结构、返回多个值 | 单元素写 `(x,)`。元素引用固定，内部列表仍可修改 |
| `dict` | 按插入顺序遍历的映射 | `d[k]` 缺键抛 KeyError，`items()` 遍历键值对 |
| `set` | 去重、成员检测、集合运算 | 空集为 `set()`，`{}` 是字典 |

字典键和集合元素必须可哈希。与 Java 的 equals/hashCode 约定相似，相等对象必须有相同哈希，作为键期间哈希应稳定。元组需要所有成员都可哈希才能作键。`True` 和 `1` 会命中同一个键。

### 6.2　列表与元组 ｜ 区分修改操作和返回值

| 语法 | 对容器的影响 | 返回值或异常 |
|---|---|---|
| `xs.append(x)`、`xs.extend(ys)` | 追加一个对象、依次追加多个元素 | 都返回 None |
| `xs.insert(i, x)` | 在指定位置前插入 | None |
| `xs.remove(x)` | 按值删除首个匹配项 | 返回 None，找不到抛 ValueError |
| `xs.pop(i)` | 按索引删除，省略 i 时删除最后一项 | 返回被删除的元素，越界抛 IndexError |
| `xs[i:j]`、`xs[i:j] = ys` | 前者读出浅拷贝，后者替换原列表区间 | 切片读取返回新列表，赋值是语句 |
| `(a, b)`、`x, y = pair` | 打包为元组、按位置解包 | 普通解包时元素数量必须匹配 |

```python
xs = [1, 2]
xs.append([3, 4])
assert xs == [1, 2, [3, 4]]
tail = xs.pop()
xs.extend(tail)
xs.remove(1)                    # 删掉值 1
removed = xs.pop(1)              # 删除索引 1 的元素
assert removed == 3
pair = ("甲", xs)
pair[1].append(5)
assert pair == ("甲", [2, 4, 5])
```

Java 的 List.remove 存在索引和值的重载，Python 用 remove 和 pop 区分。元组固定的是每个位置指向的对象，示例只修改其中列表的内容。

### 6.3　字典与集合 ｜ 缺键和去重

| 语法 | 执行规则 | 返回值 |
|---|---|---|
| `d.get(k, v)` | 缺键用 v，不写入 | 原值或 v |
| `d.setdefault(k, v)` | 缺键时写入 v | 当前键对应的值 |
| `d.update(other)` | 合并映射，同名键由后者覆盖 | None |
| `d.pop(k, v)` | 存在就删除，缺键时使用默认值 | 被删的值或 v |
| `s.add(x)`、`s.discard(x)` | 增加、移除元素，重复执行可保持相同结果 | None |
| `a & b`、`a \| b`、`a - b`、`a ^ b` | 交集、并集、差集、仅属于一方的元素 | 新集合 |

```python
teams = {}
assert teams.get("A", []) == [] and "A" not in teams
teams.setdefault("A", []).append("甲")
assert teams == {"A": ["甲"]}
expected, present = {"甲", "乙"}, {"甲", "丙"}
assert expected - present == {"乙"}
assert expected ^ present == {"乙", "丙"}
```

### 6.4　推导式 ｜ 从旧数据生成新容器

按 for 取值、if 过滤、左侧表达式转换的顺序理解推导式，类似 Stream 的 filter、map 和收集。

```python
scores = [50, 80, 80, 90]
assert [x + 1 for x in scores if x >= 60] == [81, 81, 91]
assert {x for x in scores if x >= 60} == {80, 90}
assert {i: x for i, x in enumerate(scores) if x < 60} == {0: 50}
assert ["过" if x >= 60 else "补" for x in scores] == ["补", "过", "过", "过"]
```

末尾的 if 负责过滤，可能减少元素数量。写在 for 前面的条件表达式负责选值，每轮仍产生一项。字典推导式出现重复键时保留最后写入的值。

### 6.5　案例 · 分数去重、统计和排序

```python
from collections import Counter, defaultdict

rows = [("小林", 90), ("小陈", 75), ("小周", 90), ("小吴", 50)]
scores = [score for _, score in rows]
assert list(dict.fromkeys(scores)) == [90, 75, 50]  # 保留首次出现顺序
assert Counter(scores)[90] == 2
groups = defaultdict(list)
for name, score in rows:
    groups[score].append(name)
assert groups[90] == ["小林", "小周"]
passed = {name: score for name, score in rows if score >= 60}
ranking = sorted(passed.items(), key=lambda pair: -pair[1])
assert ranking[:2] == [("小林", 90), ("小周", 90)]
```

Counter 一次计数。defaultdict 的下标访问会为缺键调用工厂，get 不会。排序稳定，同分保留原顺序。`sorted` 返回新列表，`list.sort()` 原地修改并返回 None。

### 6.6　浅拷贝与深拷贝 ｜ 二维列表为什么会整列一起变？

**浅拷贝**新建外层容器并复用元素引用。**深拷贝**递归复制嵌套对象，并记录已经复制过的对象，所以原来共享的子对象在副本内部仍可能共享。要得到彼此独立的行，应在初始化时分别创建。

```python
from copy import deepcopy

grid = [[0] * 3 for _ in range(2)]   # 每行独立
shallow = grid.copy()
shallow[0][1] = 9
assert grid == [[0, 9, 0], [0, 0, 0]]

shared = [[0]] * 2                  # 两行引用同一列表
clone = deepcopy(shared)
clone[0][0] = 9
assert shared == [[0], [0]]        # 与原表隔离
assert clone == [[9], [9]]         # 副本内仍共享行
```

二维数字表要逐行独立复制，可用 `[row.copy() for row in grid]`。

### 6.7　嵌套遍历、切片赋值与容器方法

二维列表是“元素仍为列表的列表”。各行长度可以不同。读取行列坐标时用两层 enumerate，若只想按行展开则用两层 for 的推导式，书写顺序与普通循环一致。

```python
grid = [[0, 1, 2], [3, 4], [5]]
positions = [(i, j) for i, row in enumerate(grid)
             for j, value in enumerate(row) if value % 2 == 1]
assert positions == [(0, 1), (1, 0), (2, 0)]
values = [v for row in grid for v in row]
values[1:3] = [9]                # 普通切片可以改变长度
assert values == [0, 9, 3, 4, 5]
values[::2] = [6, 7, 8]         # 步长不为 1 时必须逐项对应
assert values == [6, 9, 7, 4, 8]
del values[1::2]
assert values == [6, 7, 8]
```

| 语法 | 结果与常见误区 |
|---|---|
| `xs.count(x)`、`xs.index(x, start, stop)` | 统计相等元素、在指定区间查首次出现的原始下标。找不到时前者返回 0，后者抛 ValueError |
| `xs.reverse()`、`reversed(xs)` | 前者原地反转并返回 None，后者返回逆序迭代器 |
| `d.keys()`、`d.values()`、`d.items()` | 返回动态视图，会反映后续更新。遍历时要删键可先用 `list(d)` 固定键序列 |
| `d.popitem()`、`s.pop()` | 字典移除最后插入的键值对，集合移除任意一个元素。空容器都会抛 KeyError |
| `a <= b`、`a < b`、`a.isdisjoint(b)` | 集合的子集、真子集、无共同元素。`frozenset` 可用于把一组可哈希元素整体作为字典键 |

### 6.8　字典与排序 · 默认值何时创建？

`get(k, load())` 和 `setdefault(k, load())` 即使命中也会先调用 load。昂贵操作应放进缺键分支。

```python
cache = {"A": None}
calls = []

def load(key):
    calls.append(key)
    return key.lower()

def lookup(key):
    if key not in cache:
        cache[key] = load(key)
    return cache[key]

values = lookup("A"), lookup("B"), lookup("B")
assert values == (None, "b", "b")

assert calls == ["B"]
```

该写法适合单线程的本地字典。并发调用可能同时发现缺键，不能据此保证只加载一次。

| 场景 | 写法与原因 |
|---|---|
| 每个键都需要独立列表 | `{k: [] for k in keys}`。`dict.fromkeys(keys, [])` 会让所有键共享同一个列表 |
| 分数降序，同分姓名升序 | `sorted(rows, key=lambda r: (-r.score, r.name))`。整体设置 `reverse=True` 会把姓名也倒排 |
| 循环中反复判断 ID 是否存在 | 若元素可哈希，在循环外一次建立 `allowed = set(ids)`，避免每轮重新遍历或建集合 |
| 高频从队首取值 | `deque.popleft()` 避免 `list.pop(0)` 每次移动剩余元素 |

## 7　异常处理 ｜ 在能处理的层次捕获

### 7.1　异常对象与传播路径

**异常**是程序执行期间报告错误的对象。抛出异常后，当前代码块剩余语句被跳过，解释器沿调用栈寻找匹配的处理器。若始终没有匹配项，异常就会传到顶层并报告调用栈。

Python 没有 Java 式受检异常声明。`raise` 抛异常，`except` 从上到下匹配，子类放前面。常见错误可按来源排查。

| 现象 | 优先检查 |
|---|---|
| `TypeError` / `ValueError` | 操作是否支持该类型 / 类型可接受但值是否非法 |
| `KeyError` / `IndexError` / `AttributeError` | 缺键 / 越界 / 对象没有该属性 |
| `NameError` / `UnboundLocalError` | 名称找不到 / 局部变量赋值前被读取 |
| `FileNotFoundError` / `PermissionError` | 工作目录、文件是否存在 / 路径权限 |

### 7.2　捕获、抛出与清理

| Python 语法 | 作用 | Java 对照 |
|---|---|---|
| `try:` | 只放需要保护的操作 | try |
| `except ValueError as exc:` | 捕获指定异常或其子类，exc 绑定异常实例 | catch |
| `except (TypeError, ValueError):` | 两种异常共用处理逻辑 | 多异常捕获 |
| `else:` | try 正常走完后执行 | 将成功路径单独写出 |
| `finally:` | 离开结构前执行，包括 return 和异常传播路径 | finally |
| `raise ValueError("原因")` | 创建并抛出异常 | throw |
| `raise 新异常 from 原异常` | 转换错误类型并保留原因 | 构造异常时传入 cause |

```python
def parse(raw):
    events = []
    try:
        value = int(raw)
    except ValueError:
        events.append("转换失败")
    else:
        events.append(value)
    finally:
        events.append("清理")
    return events

assert parse("0") == [0, "清理"]
assert parse("无") == ["转换失败", "清理"]
```

若传入 None，`int(None)` 触发 TypeError。当前 except 只匹配 ValueError，因此先执行 finally，再将 TypeError 交给调用方，不会执行末尾的 return。

- 把可能失败的操作留在 try，成功后的工作放在 else。else 中的错误不会被同组 except 捕获。
- `except` 中单写 `raise` 原样重抛。`raise ... from exc` 建立异常链。看 traceback 先读末行，再沿调用栈定位自己的代码，有异常链时回看原始原因。
- `except Exception` 不捕获 KeyboardInterrupt、SystemExit 等直接继承 BaseException 的异常。避免裸 `except:` 意外吞掉退出信号。

### 7.3　自定义异常与异常链

**自定义异常**可以把底层转换错误翻译成业务错误。这里用 `ScoreImportError` 补上行号，并通过 `from exc` 保留原始原因。

```python
class ScoreImportError(ValueError):
    pass

def parse_scores(lines):
    result = []
    for line_no, raw in enumerate(lines, start=1):
        try:
            result.append(int(raw.strip()))
        except ValueError as exc:
            raise ScoreImportError(f"第 {line_no} 行无法转成整数，原值为 {raw!r}") from exc
    return result

assert parse_scores(["0", " 90 "]) == [0, 90]
try:
    parse_scores(["90", "  ", "75"])
except ScoreImportError as exc:
    assert "第 2 行" in str(exc) and isinstance(exc.__cause__, ValueError)
else:
    raise AssertionError("空白行应报错")
```

### 7.4　用条件断点定位错误行

**断点**让程序暂停，以便查看变量和调用栈。用上例中的第二行空白文本复现错误。

1. 在 `result.append(...)` 处加条件断点 `line_no == 2 and not raw.strip()`，定位失败用例。
2. 此时 `repr(raw)` 为 `'  '`，`raw.strip()` 为空串，result 为 `[90]`。单步执行会进入 except。
3. 将约定写成测试。真实数据含敏感字段时只记录行号和字段名。

### 7.5　异常处理 · 捕获范围决定你会隐藏哪些错误

| 写法 | 隐患 | 改法 |
|---|---|---|
| `except ValueError or TypeError:` | `or` 先求值，结果是 ValueError，只捕获第一种 | `except (ValueError, TypeError):` |
| `except Exception: return []` | 读取失败与“确实没有数据”无法区分 | 仅捕获约定可恢复的异常，其余向上抛出 |
| `finally: return result` | 可能覆盖 try 的返回值，甚至吞掉未处理异常 | finally 只做清理，正常结果在 try 或 else 返回 |
| 每层都打印异常再抛出 | 同一故障重复记录，关键上下文淹没在日志里 | 底层补充原因，负责处理失败的入口用 `logger.exception(...)` 记录一次 |

**缩小 try 的范围**。若只有配置文件不存在时才允许用默认值，就只把读取该文件的操作放进 try。解析及后续操作放进 else，避免把其他文件缺失、权限不足或 JSON 损坏误判成首次启动。

## 8　函数 ｜ 从传参到闭包和装饰器

**函数**把一段可重复调用的逻辑封装成对象。调用者提供实参，Python 将它们绑定给形参，执行函数体，再把结果交还调用者。函数可以直接定义在模块中，无需像 Java 方法一样依附于类。

**基本语法**

```text
def 函数名(形参: 参数类型 = 默认值) -> 返回类型:
    """说明函数的用途。"""
    函数体
    return 表达式
```

类型标注、默认值和 return 都可以省略。`->` 描述预期的返回类型。`return` 立即结束当前函数的正常执行，若存在待执行的 finally，会先完成清理。

`fn` 是函数对象，`fn()` 才发起调用。位置实参按顺序匹配，关键字实参按名字匹配。同一形参传两次会抛 TypeError。

### 8.1　读懂函数签名

`return total, count` 返回可解包的元组。同一作用域重复定义同名函数会重新绑定名称，无法靠参数列表实现 Java 式重载。

```python
def report(title, /, *scores, limit=60, **meta):
    """返回标题、达标人数和附加信息。"""
    return title, sum(s >= limit for s in scores), meta

values = [59, 60, 90]
options = {"limit": 60, "team": "A"}
assert report("周测", *values, **options) == ("周测", 2, {"team": "A"})
```

| 记号 | 定义时 | 调用时 |
|---|---|---|
| `/` | 左侧参数只能按位置传 | 第一个实参直接写 `"周测"` |
| `*scores` | 收集剩余位置实参为元组 | `*values` 把可迭代对象展开 |
| `limit=60` | 位于星号后，只能按关键字传。无可变参数时可写 `def f(*, limit=60)` | `limit=80` |
| `**meta` | 收集剩余关键字实参为字典 | `**options` 展开字符串键映射，重复传入同一参数会报错 |

**默认值何时创建？** 每次执行 def 时计算一次。若写 `def add(x, items=[])`，所有省略 items 的调用会共用同一列表。

```python
def add(x, items=None):
    if items is None:
        items = []
    items.append(x)
    return items

given = []
result = add(1, given)
assert result is given and given == [1]
extra = add(2), add(3)
assert extra == ([2], [3])
```

这里写 `items = items or []` 会丢掉调用方传来的空列表。形参拿到同一对象，原地修改对外可见，重新赋值只影响局部名称。

### 8.2　作用域与闭包 ｜ 外层函数结束后，谁还记得上次的值？

**作用域**决定一段代码能直接使用哪些名字。**命名空间**保存名字到对象的映射。**闭包**让内部函数在执行时继续访问定义位置的外层函数变量，即使外层调用已经结束。

| 语法 | 含义 |
|---|---|
| `def outer(...):` 内定义 `def inner(...):` | 每次调用 outer 都可以创建新的内部函数 |
| `return inner` | 将函数对象交给调用方，保留稍后执行的机会 |
| `return inner()` | 立即执行内部函数，并返回它的执行结果 |
| `nonlocal x` | 在当前函数中把对 x 的赋值指向外层函数已存在的绑定 |

普通函数体读取名称时可按 **LEGB** 查找，依次是当前函数局部、外层函数、当前模块全局、内置名称。`if` 和 `for` 不创建独立的函数作用域。模块全局也只属于该模块。

原讲义的平均值函数把每次输入放入列表。先保留这个写法，观察两次创建的函数是否共享历史。

```python
def make_averager():
    nums = []
    def averager(n):
        nums.append(n)
        return sum(nums) / len(nums)
    return averager

a = make_averager()
b = make_averager()
history = [a(50), a(30), a(10)]
other = b(100)
assert history == [50, 40, 30] and other == 100

assert a.__code__.co_freevars == ("nums",)
```

1. `make_averager()` 创建列表和内部函数，返回的是函数对象。此时还没录入任何分数。
2. `nums` 在外层定义、内层使用，对内层而言是**自由变量**。内部函数通过闭包保留对这个绑定的访问，外层调用结束后仍能读写对应列表。
3. 第一次 `a(50)` 后列表为 `[50]`，第二次 `a(30)` 访问同一列表。创建 b 时重新执行外层，得到另一个列表。
4. 返回函数是把闭包带出作用域的常见方式。判断是否捕获了外层变量才是关键。返回内置函数 `len` 也属于高阶函数的用法，却没有捕获任何外层局部变量。

### 8.3　改成常量空间，为什么需要 nonlocal？

第 k 次调用原版要累加 k 个数，连续录入 n 次累计耗时 O(n²)，还保留全部历史。只关心平均值时，保存总和与数量即可。

```python
def make_averager():
    total = count = 0
    def averager(n):
        nonlocal total, count
        total += n
        count += 1
        return total / count
    return averager

avg = make_averager()
history = [avg(x) for x in (50, 30, 10)]
assert history == [50, 40, 30]
```

| 内层代码 | Python 如何处理 |
|---|---|
| `nums.append(n)` | 读取外层绑定，修改列表内容，无需重新绑定 nums |
| `total += n` | 先读后写。若没有声明，赋值使 total 被判为局部变量，第一次读就触发 `UnboundLocalError` |
| `nonlocal total` | 写回最近的、已有该绑定的外层函数作用域。外层不存在该绑定时语法检查失败 |
| `global total` | 写入当前模块的同名全局变量，会破坏不同平均器间的隔离 |

Java Lambda 捕获的局部变量必须是 final 或 effectively final，引用指向的对象依旧可以修改。Python 还允许用 `nonlocal` 更新外层绑定。若同一个闭包被多个请求共用，状态也会跨请求共享。计数和求和没有自动同步保障。

### 8.4　延迟绑定 ｜ 为什么三个回调都返回 2？

```python
def callbacks():
    late, fixed = [], []
    for i in range(3):
        late.append(lambda: i)
        fixed.append(lambda i=i: i)
    return late, fixed

late, fixed = callbacks()
assert [f() for f in late] == [2, 2, 2]
assert [f() for f in fixed] == [0, 1, 2]
```

late 在调用时读取同一个 i。fixed 的 `i=i` 在定义时保存当前引用，后续修改可变对象仍可见。若不能让调用者覆盖默认值，可用工厂 `def bind(i): return lambda: i`。

### 8.5　装饰器 ｜ 从课堂的开始、结束日志推导 @

装饰器接收函数或类，将返回的对象绑定到原名称。最常见的做法是返回包装函数。

| 写法 | 等价关系与用途 |
|---|---|
| 在函数定义上方写 `@deco` | 定义完成后执行相当于 `f = deco(f)` 的绑定 |
| `@deco("参数")` | 先用配置生成装饰器，见 8.6 |
| 上方写 `@a`，下方写 `@b` | 包装结果相当于 `f = a(b(f))` |
| 在类定义上方写 `@deco` | 装饰器接收类对象，例如第 11 章的 dataclass |

先手动包装加法函数，观察返回值、关键字参数和异常如何传递。

```python
from functools import wraps

def begin_end(fn):
    @wraps(fn)
    def wrapper(*args, **kwargs):
        print("开始", fn.__name__)
        try:
            return fn(*args, **kwargs)
        finally:
            print("结束", fn.__name__)
    return wrapper

def add(a, b):
    return a + b

original = add
add = begin_end(add)
result = add(2, b=3)
assert result == 5
assert add.__name__ == "add" and add.__wrapped__ is original
```

把最后的手动包装换成在原定义上方写 `@begin_end`，即可得到相同的包装效果。两种写法选一种，同时使用会记录两遍。

| 时刻 | 实际发生的事 |
|---|---|
| 执行函数定义 | `begin_end` 收到原函数，创建并返回 wrapper。wrapper 通过闭包记住 fn |
| 调用 `add(2, b=3)` | 进入 wrapper，`args == (2,)`，`kwargs == {"b": 3}` |
| 调用原函数 | 展开参数，得到 5，finally 打印结束，然后调用方收到 5 |
| 原函数抛异常 | finally 仍执行，异常继续向外传播。“结束”只表示退出，不能当成成功 |

**Java 对照**　类似 Spring AOP 的环绕通知。Python 在定义时直接应用装饰器，无需容器扫描。调用原先保存的 original 会绕过包装。

`@wraps(fn)` 复制名称、文档等元数据并设置 `__wrapped__`，方便调试与 `inspect.signature` 追溯原签名。它不会自动转发实参或返回值。少写内层 return，调用方会收到 None。少写外层 return，被装饰的名字就会绑定到 None。

### 8.6　带参数与叠加 ｜ 定义一次，调用多次

```python
from functools import wraps

events = []

def trace(label):
    events.append(f"求值 {label}")
    def decorate(fn):
        events.append(f"包装 {label}")
        @wraps(fn)
        def wrapper(*args, **kwargs):
            events.append(f"进入 {label}")
            try:
                return fn(*args, **kwargs)
            finally:
                events.append(f"退出 {label}")
        return wrapper
    return decorate

@trace("A")
@trace("B")
def divide(a, b):
    events.append("业务")
    return a / b

assert events == ["求值 A", "求值 B", "包装 B", "包装 A"]
events.clear()
result = divide(6, 2)
assert result == 3
assert events == ["进入 A", "进入 B", "业务", "退出 B", "退出 A"]
events.clear()
try:
    divide(1, 0)
except ZeroDivisionError:
    assert events[-2:] == ["退出 B", "退出 A"]
else:
    raise AssertionError("异常应继续传播")
```

`trace(label)` 返回装饰器，`decorate(fn)` 返回包装函数，`wrapper` 返回业务结果。表达式自上而下求值，包装自下而上应用，最终为 `A(B(原函数))`。

日志放在缓存外层会记录每次调用，内层只记录实际计算。计时异步函数时，包装器也应使用 async def 并执行 `return await fn(*args, **kwargs)`。

### 8.7　高阶函数与递归 ｜ 上台阶

**高阶函数**可以接收函数参数，也可以返回函数。**匿名函数**用 `lambda 参数: 表达式` 创建，调用时自动返回该表达式的值。类似 Java Lambda，适合短小的映射、筛选或排序规则。

| 语法 | 每次如何调用传入的函数 | 返回结果 |
|---|---|---|
| `map(fn, xs)` | 对每个 x 计算 `fn(x)` | 惰性迭代器 |
| `filter(test, xs)` | 保留 `test(x)` 为真的原元素 | 惰性迭代器 |
| `reduce(fn, xs, initial)` | 将上一步结果和下一个元素传给 fn | 最终累积值 |
| `sorted(xs, key=fn)` | 为每项计算排序键，按键比较 | 新列表 |

```python
from functools import reduce

passed = filter(lambda n: n >= 60, [50, 60, 80])
squares = map(lambda n: n * n, passed)
total = reduce(lambda total, n: total + n, squares, 0)
assert total == 10000
assert list(squares) == []

```

求和、乘积优先用 `sum`、`math.prod`。

**递归**指函数在求解时直接或间接调用自身。先确定无需再调用的终止条件，再保证每次调用都向它靠近。以下例子还会用到缓存装饰器，观察它如何减少重复调用。

每步走 1 或 2 级，到达 n 的最后一步来自 n−1 或 n−2。约定零级台阶有一种走法，即什么都不做，这样两级自然得到两种。以下只接受非负整数。

```python
from functools import cache

def check_steps(n):
    if type(n) is not int or n < 0:
        raise ValueError("台阶数必须是非负整数")

@cache
def ways(n: int) -> int:
    check_steps(n)
    return 1 if n < 2 else ways(n - 1) + ways(n - 2)

def iterative(n: int) -> int:
    check_steps(n)
    a, b = 1, 1
    for _ in range(n):
        a, b = b, a + b
    return a

count = ways(10)
assert count == iterative(10) == 89
assert ways.cache_info().hits > 0

```

递归调用也经过缓存。`@cache` 要求参数可哈希、无容量上限，可用 `cache_clear()` 清空。缓存减少重复计算，不能降低递归深度。大 n 优先用迭代版。

### 8.8　常用内置函数与空输入

| 语法 | 返回值与边界 |
|---|---|
| `any(可迭代对象)` | 遇到首个真值就返回 True，空输入返回 False |
| `all(可迭代对象)` | 遇到首个假值就返回 False，空输入返回 True |
| `next(迭代器, 默认值)` | 取下一项，耗尽时返回默认值。省略默认值会抛 StopIteration |
| `max(xs, key=函数, default=None)` | 按键返回最大元素本身，并列时返回首个，空输入用默认值。min 同理 |
| `sum(xs, start)` | 从 start 开始累加，省略时从 0 开始 |

**空输入陷阱**　若要求至少一条记录且全员及格，对分数列表写 `bool(scores) and all(x >= 60 for x in scores)`。生成器即使耗尽也通常为真，应在一次遍历中同时统计人数和结果。

### 8.9　查看命名空间与函数文档

`globals()` 返回当前模块的全局命名空间，`locals()` 给出当前局部名称的映射。它们适合观察变量来源。在函数体中应直接赋值修改局部变量，不依赖修改 locals 返回的字典生效。

函数参数会遮住模块同名变量。查看函数来源与说明用 `fn.__module__`、`fn.__qualname__`、`fn.__doc__` 或 `help(fn)`。

### 8.10　函数与缓存 · 调用时机和返回值共享

| 容易忽略的区别 | 编码技巧 |
|---|---|
| `key=str.lower` 与 `key=str.lower()` | 前者传函数供排序时调用，后者立即调用且缺少接收者。注册回调时同样区分 `fn` 和 `fn()` |
| `def create(now=datetime.now()):` | 默认时间在定义时就已求值。需要每次取当前时间时，默认值设为 None，在函数体内判断并取值 |
| `save(data, True, False)` | 布尔参数看不出含义。定义为 `def save(data, *, overwrite=False, sync=False):`，调用用 `save(data, overwrite=True)` |
| `fn(x=1, **opts)` | opts 也含 x 时抛 TypeError。需要覆盖时先合并字典，`fn(**{**opts, "x": 1})` 让显式值优先 |

**缓存会复用返回对象**。如果缓存函数返回列表，调用方的一次 append 就可能改掉下一次查询结果。缓存不可变数据，确实需要编辑时再创建副本。

```python
from functools import lru_cache

@lru_cache(maxsize=128)
def fields(header: str) -> tuple[str, ...]:
    return tuple(part.strip() for part in header.split(","))

editable = list(fields("name, score"))
editable.append("rank")
assert fields("name, score") == ("name", "score")
```

这里元组中的字符串也不可变。若元素本身是字典，转成元组仍会共享内部字典。缓存键还应涵盖影响结果的上下文，例如语言或租户，否则相同参数可能复用错误结果。

## 9　模块与包 ｜ 导入也会执行代码

### 9.1　模块、包与导入语法

模块有独立的命名空间。包可包含子模块。pip 安装的项目名可能与导入名不同。Python 的 import 会执行查找、加载和名称绑定。

| 语法 | 当前作用域获得的名字 | 调用示例 |
|---|---|---|
| `import math` | 模块对象 math | `math.sqrt(9)` |
| `import math as m` | 模块的本地别名 m | `m.sqrt(9)` |
| `from math import sqrt` | 模块中的函数 sqrt | `sqrt(9)` |
| `from math import sqrt as root` | 函数的本地别名 root | `root(9)` |
| `from .stats import average` | 当前包的 stats 模块中的 average | `average(stream)` |

`as` 只改变本地名称。`import math as m` 后可用 `dir(m)` 查看模块属性。

### 9.2　包的目录结构、模块缓存与入口

一个 `.py` 文件通常对应一个模块。常规包是带 `__init__.py` 的目录，也有可省略该文件的命名空间包。可把项目组织成下面这样。

```text
project/
    grades/
        __init__.py
        stats.py
        main.py
```

在 main.py 用 `from .stats import average`，从 project 目录运行 `python -m grades.main`，保留相对导入所需的包上下文。

- 首次导入通常执行模块顶层语句，后续按模块名从 `sys.modules` 复用。函数定义、默认值求值和装饰器应用都可能在导入阶段发生。避免顶层直接读文件、连接服务或启动任务。
- `import stats as st` 每次通过 `st.average` 查属性。`from stats import average` 只绑定当时的对象，测试替换见 9.6。
- 循环导入时，另一方可能还没执行到所需的定义。优先把共享模型抽到独立模块。遇到意外导入，检查 `sys.path` 和模块的 `__file__`，例如项目里的 `csv.py` 可能遮蔽标准库。
- `if __name__ == "__main__":` 保护入口。下面这段直接运行时执行检查，作为模块导入时只提供函数。

```python
import re

def valid_code(text: str) -> bool:
    return re.fullmatch(r"[A-Z]{2}-[0-9]{4}", text) is not None

if __name__ == "__main__":
    assert valid_code("PY-2024")
    assert not valid_code("PY-2024-extra")
```

### 9.3　标准库的选择与常用语法

标准库随解释器发行。缺模块时检查环境和搜索路径，找不到模块中的指定名称时检查导出及循环导入。

| 模块 | 常用入口 |
|---|---|
| `re` | `search` 查首个命中，`match` 从开头匹配，`fullmatch` 要求完整匹配。原始字符串 `r"\d+"` 减少反斜杠转义 |
| `random`、`math` | `choice` 从非空序列抽取，`randint(a, b)` 包含两端。`ceil` 向上取整，`floor` 向下取整 |
| `time`、`datetime` | `time.time()` 取时间戳，`perf_counter()` 的差值测耗时，日期运算用 `date`、`timedelta` |
| `turtle`、`socket` | 前者用于绘图练习。后者提供套接字接口，TCP 是字节流，一次读取可能只得到部分消息 |

### 9.4　自定义模块、包的导出与运行环境

| 写法 | 使用场景 |
|---|---|
| 在 `hello/__init__.py` 中写 `from .a import greet` | 包初始化时将子模块函数公开为 `hello.greet`。仅导入包不保证自动加载全部子模块 |
| `__all__ = ["greet"]` | 定义星号导入时公开的名称，无法阻止显式访问其他名字 |
| `sys.argv[1:]`、`sys.platform` | 查看入口名之后的参数列表、平台标识。参数解析见 A.1 |
| `sys.modules.get("math")`、`pprint.pformat(obj)` | 检查已加载模块、将嵌套数据排版成便于调试的字符串 |

安装第三方包示例为 `python -m pip install numpy`。确认解释器路径见 1.6。

### 9.5　外部程序调用 · 读取输出与退出状态

`subprocess.run` 类似 Java ProcessBuilder，可捕获输出、设置超时并检查退出码。下面启动本机解释器。

```python
import subprocess
import sys

def run_python(code):
    return subprocess.run(
        [sys.executable, "-c", code],
        capture_output=True, text=True, timeout=5, check=True
    )

result = run_python("print(6 * 7)")
assert result.stdout.strip() == "42" and result.returncode == 0
try:
    run_python("raise SystemExit(3)")
except subprocess.CalledProcessError as exc:
    assert exc.returncode == 3
else:
    raise AssertionError("应收到非零退出码")
```

命令与参数逐项传入。非零退出码配合 `check=True` 触发 CalledProcessError，超时抛 TimeoutExpired。不要把外部输入当作 `-c` 源码。

### 9.6　测试技巧 · 替换代码实际查找的名称

`patch` 应替换调用处查找的名称。下面假定 orders 和 pricing 都是顶层模块。

| orders.py 中的写法 | 调用处 | 测试中应替换的位置 |
|---|---|---|
| `from pricing import quote` | `quote(item)` | `patch("orders.quote")` |
| `import pricing` | `pricing.quote(item)` | `patch("pricing.quote")`，通过模块属性查找 |
| `from pricing import quote as get_price` | `get_price(item)` | `patch("orders.get_price")` |

若签名为 `def total(item, lookup=quote):`，默认值已保存函数对象。测试时显式传入 `lookup=fake_quote`。

## 10　文件与 I/O ｜ 用 CSV 成绩表验证前面的知识

### 10.1　路径、文件对象与打开模式

文件对象维护读写位置。文本流处理 str，类似 Reader/Writer。二进制流处理 bytes，类似 InputStream/OutputStream。

文本用 `open(path, encoding="utf-8")` 或 `path.open(encoding="utf-8")`，二进制用 `open(path, "rb")`，不传编码。

相对路径以当前工作目录为起点，见 1.5。

| 操作 | 行为 |
|---|---|
| `r`、`w`、`a`、`x` | 读取、创建或截断、追加、仅新建。`w` 在打开成功时就清空已有文件 |
| `b`、`+` | 前者选择二进制模式读写 bytes，后者增加读写能力，例如 `r+` 不截断 |

### 10.2　游标与读写方法

| 语法 | 操作与返回值 |
|---|---|
| `f.read(n)` | 最多读取 n 个字符或字节。省略 n 时读取剩余全部内容 |
| `f.readline()`、`f.readlines()` | 单行或剩余行列表。文本流末尾返回空串，空白行可能是 `"\n"`。大文件用 `for line in f` |
| `f.write(data)` | 写入数据并返回写入的字符数或字节数，不自动换行 |
| `f.writelines(lines)` | 依次写入各项，不自动插入分隔符，返回 None |
| `f.seek(0)`、`f.tell()` | 回到开头、查询位置。文本流位置可用于恢复读取，不宜当字符下标 |
| `f.close()` | 关闭流并释放资源，关闭后不能继续读写 |

```python
from io import StringIO

with StringIO() as f:
    written = f.write("甲\n乙")
    end = f.read()
    f.seek(0)
    first, rest = f.readline(), f.read()
    assert written == 3 and end == ""
    assert (first, rest) == ("甲\n", "乙")

assert f.closed
```

### 10.3　上下文管理器与资源释放

`with expr as x:` 调用管理器的 `__enter__`，把返回值绑定给 x。成功进入后，即使 return 或抛异常也会调用 `__exit__`，后者返回真值可抑制异常。具体清理动作由管理器决定。普通文件会关闭，SQLite 连接处理事务但不自动关闭，见 E.2。

<a id="csv-average"></a>

### 10.4　综合案例 · 按列名流式计算平均分

`csv.reader` 逐条产生字段列表。`DictReader` 默认把首条记录作为列名，后续按列名取值，避免依赖列顺序。

**输入约定**　空文件、缺少或重复“成绩”列均报错。表头合法且无数据记录时返回 None。空白物理行由 DictReader 跳过。成绩按 `int` 的十进制文本规则解析，允许空白、正负号和合法的位间下划线，转换后须在 0～100 之间。

```python
import csv
from io import StringIO
from pathlib import Path
from tempfile import TemporaryDirectory
from typing import TextIO

def average(stream: TextIO) -> float | None:
    reader = csv.DictReader(stream)
    if not reader.fieldnames or reader.fieldnames.count("成绩") != 1:
        raise ValueError("表头必须有且只有一个成绩列")
    total = count = 0
    for row in reader:
        raw = row["成绩"]
        try:
            score = int(raw)
        except (TypeError, ValueError) as exc:
            raise ValueError(f"第 {reader.line_num} 行成绩无效：{raw!r}") from exc
        if not 0 <= score <= 100:
            raise ValueError(f"第 {reader.line_num} 行成绩越界")
        total += score
        count += 1
    return total / count if count else None

for text, expected in [("成绩\n", None), ("成绩\n0\n", 0), ("成绩\n1_0\n", 10)]:
    value = average(StringIO(text))
    assert value == expected

for bad in ("", "姓名", "成绩,成绩", "姓名,成绩\n甲,", "成绩\n101", "成绩\n缺考"):
    try:
        average(StringIO(bad))
    except ValueError:
        pass
    else:
        raise AssertionError(bad)

with TemporaryDirectory() as folder:
    path = Path(folder) / "data.csv"
    with path.open("w", encoding="utf-8-sig", newline="") as f:
        csv.writer(f).writerows([["姓名", "成绩"], ["林,甲", 90], ["乙", 70]])
    with path.open("r", encoding="utf-8-sig", newline="") as f:
        result = average(f)
    assert result == 80
```

- `newline=""` 把换行处理交给 csv 模块。姓名里的逗号由读写器处理，手动 `split(",")` 会把它拆错。`utf-8-sig` 读取时兼容有无 UTF-8 BOM 的文件。
- `reader.line_num` 记录读过的物理行数，含换行的引号字段会跨行。这里报出当前记录的结束行。示例遇到第一条错误即停止。
- 若要求纯 ASCII 数字，转换前检查 `raw is not None and raw.isascii() and raw.isdecimal()`，见 2.8。
- 跨语言传输结构化数据可用 `json.dump/load`。`pickle` 能保存更多 Python 对象，反序列化可能执行代码，只加载可信来源的数据。

### 10.5　JSON 与逐行读取

`json.dump/load` 处理文件对象，`json.dumps/loads` 处理字符串。单个文档用 `json.load(f)`，JSON Lines 逐行解析。

```python
import json
from io import StringIO

stream = StringIO()
for score in (0, 90):
    stream.write(json.dumps({"score": score}) + "\n")
stream.seek(0)
scores = [json.loads(line)["score"] for line in stream]
assert scores == [0, 90]
```

每条记录单独占一行，便于追加。JSON 编码器会转义字符串内部的换行符。

### 10.6　分块复制二进制文件与随机定位

二进制模式跳过解码和换行转换，适合复制图片或压缩包。

```python
from pathlib import Path
from tempfile import TemporaryDirectory

def copy_binary(source: Path, target: Path, chunk_size=64 * 1024):
    if type(chunk_size) is not int or chunk_size <= 0:
        raise ValueError("块大小必须为正整数")
    total = 0
    with source.open("rb") as src, target.open("xb") as dst:
        while block := src.read(chunk_size):
            total += dst.write(block)
    return total

with TemporaryDirectory() as folder:
    src, dst = Path(folder) / "in.bin", Path(folder) / "out.bin"
    src.write_bytes(b"\x00\xffabc")
    copied = copy_binary(src, dst, 2)
    assert copied == 5 and src.read_bytes() == dst.read_bytes()
    with dst.open("rb") as f:
        f.seek(-2, 2)
        position, tail = f.tell(), f.read()
        assert (position, tail) == (3, b"bc")
```

`xb` 拒绝覆盖已有文件。二进制流的 `seek(offset, whence)` 从开头（0）、当前位置（1）或末尾（2）计算偏移。文本流不支持任意非零相对偏移。

### 10.7　目录与文件操作对照

| 用途 | 旧课 os 写法 | pathlib 写法与注意事项 |
|---|---|---|
| 当前目录、列出子项 | `os.getcwd()`、`os.listdir(path)` | `Path.cwd()`、`path.iterdir()`。listdir 返回名称列表，iterdir 逐个产生路径对象 |
| 改变工作目录 | `os.chdir(path)` | 影响整个进程的相对路径解析。库函数宜接收根路径并用 `root / name` 拼接 |
| 创建目录 | `os.mkdir(path)` | `path.mkdir(parents=True, exist_ok=True)` 同时创建缺失的上层目录 |
| 重命名 | `os.rename(src, dst)` | `src.rename(dst)`。同目录改名用 `src.with_name("新名.txt")` 构造目标路径 |
| 移除文件、空目录 | `os.remove(path)`、`os.rmdir(path)` | `path.unlink()` 用于文件，`path.rmdir()` 只移除空目录 |

### 10.8　文件处理 · 边界、资源与数据丢失

| 症状 | 原因与处理 |
|---|---|
| `ValueError: I/O operation on closed file` | 在 with 内 `return (line.strip() for line in f)`，真正迭代时文件已关闭。让调用方在 with 内消费，或用下方写法 |
| 处理失败后原文件变空 | `open(path, "w")` 打开时立即截断。更新重要文件时先在同目录写临时文件，完成校验并关闭后再用 `os.replace` 替换 |
| 拼接后根目录消失 | 绝对路径会覆盖原路径。Windows 的 `\temp` 还能保留盘符并重置目录。若限定在根目录内，先解析路径再用 `candidate.relative_to(root)` 检查归属，不能只靠 `is_absolute()` |
| 读完 JSON 后数字键查不到 | JSON 对象的键是字符串。`{1: "甲"}` 序列化再读回会得到 `{"1": "甲"}`，应统一键的类型 |

**谁打开，谁关闭。** 生成器第一次取值才执行函数体。如果流已经打开，把关闭逻辑放在尚未启动的生成器内部，即使调用生成器的 close 也不会执行该逻辑。让外层 with 管理生命周期，生成器只负责转换。

```python
from io import StringIO

def nonblank(stream):
    for line in stream:
        if text := line.strip():
            yield text

with StringIO("\n甲\n乙\n") as source:
    rows = nonblank(source)
    first = next(rows)             # 只取首项即停止
    assert first == "甲"
assert source.closed
```

## 11　面向对象 ｜ 从数据类到行为协议

类定义行为，实例持有具体状态。以 Grade 为例，score 保存分数，describe 生成展示文本。

### 11.1　实例、类属性与三种方法

`class 子类(父类):` 声明继承，可省略父类。调用 `类名(实参)` 时，`__new__` 创建实例，`__init__` 初始化并返回 None。普通实例方法 `obj.method(x)` 相当于 `type(obj).method(obj, x)`，其中 self 类似 Java 的 this。

**案例 · 把成绩行映射成对象**。`dataclass` 可生成初始化、展示和值比较方法，适合承载数据。与 Java record 对照时注意默认仍可修改，下面显式使用 `frozen=True` 限制字段重新赋值。

```python
from dataclasses import dataclass
from typing import ClassVar

@dataclass(frozen=True, slots=True)
class Grade:
    name: str
    score: int
    pass_mark: ClassVar[int] = 60

    def __post_init__(self):
        if type(self.score) is not int or not 0 <= self.score <= 100:
            raise ValueError("成绩必须是 0～100 的整数")

    @classmethod
    def from_row(cls, row: dict[str, str]):
        return cls(row["姓名"].strip(), int(row["成绩"]))

    @staticmethod
    def format_score(score: int) -> str:
        return f"{score:03d}"

    @property
    def passed(self) -> bool:
        return self.score >= self.pass_mark

    def describe(self) -> str:
        return f"{self.name} {self.format_score(self.score)}"

g = Grade.from_row({"姓名": " 小林 ", "成绩": "90"})
assert g == Grade("小林", 90)
assert g.passed and g.describe() == "小林 090"
```

| 形式 | 自动传入 | 选择依据 |
|---|---|---|
| 实例方法 | `self` | 读取或修改具体实例，例如 describe |
| `@classmethod` | `cls` | 备用构造器，子类调用时 `cls(...)` 也随之变化 |
| `@staticmethod` | 无 | 只在概念上归属于该类的工具函数，也可放在模块级 |
| `@property` | 读取时传 self | 把廉价的计算结果暴露成属性，用 `g.passed` 读取。需要受控写入可配 `@属性名.setter` |

普通实例通常有 `__dict__`。此处 `slots=True` 限制属性并省去实例字典。`ClassVar` 将及格线排除在实例字段之外。冻结的边界见 11.8。

### 11.2　类属性的共享与封装

封装把状态与校验规则放在一起。只定义 getter 时属性只读，受控写入见 11.3 的年龄校验。

类属性 `records = []` 由实例共享。`self.records.append(x)` 修改共享列表，`self.records = []` 通常会创建同名实例属性。独立容器用默认工厂。

```python
from dataclasses import dataclass, field

@dataclass
class GradeBook:
    scores: list[int] = field(default_factory=list)

    def __len__(self):
        return len(self.scores)

    def __iter__(self):
        return iter(self.scores)

a, b = GradeBook(), GradeBook()
a.scores.append(90)
assert len(a) == 1 and sum(a) == 90 and not b
```

`_age` 表示内部使用的约定。`__age` 会触发名称改写，主要用于减少继承中的命名冲突，仍可被访问。

### 11.3　继承、多态与鸭子类型

**继承**让子类复用父类实现。**重写**是在子类中提供同名方法来改变行为。**多态**让同一调用表达式根据实际对象执行不同实现。**鸭子类型**关注对象能否完成所需操作，允许无共同业务父类的对象参与同一调用。

```python
class Person:
    def __init__(self, name, age):
        self.name = name
        self.age = age               # 创建时也会走 setter

    @property
    def age(self):
        return self._age

    @age.setter
    def age(self, value):
        if type(value) is not int or value < 0:
            raise ValueError("年龄必须是非负整数")
        self._age = value

    def label(self):
        return f"{self.name}，{self.age} 岁"

class Student(Person):
    def __init__(self, name, age, school):
        super().__init__(name, age)
        self.school = school

    def label(self) -> str:
        return f"{super().label()}，{self.school}"

student = Student("小林", 18, "一中")
student.age = 19
assert student.label() == "小林，19 岁，一中"
assert issubclass(Student, Person) and isinstance(student, Person)
try:
    student.age = -1
except ValueError:
    assert student.age == 19
else:
    raise AssertionError("无效年龄不应写入")
```

`issubclass(子类, 父类)` 问两个类的继承关系，`isinstance(实例, 类)` 问实例能否归属该类型。

子类定义自己的初始化方法时，按需用 `super().__init__(...)` 完成父类初始化。多继承的调用顺序见 11.6。

`Protocol` 让类型检查器按方法签名判断兼容性。把下面的接口单独放在调用方，前面的 Student 无需显式声明 implements 就能满足要求。

```python
from typing import Protocol

class Labeled(Protocol):
    def label(self) -> str: ...

def render(obj: Labeled) -> str:
    return f"[{obj.label()}]"

class Tag:
    def label(self) -> str:
        return "待处理"

assert render(Tag()) == "[待处理]"
```

Protocol 支持结构化类型检查。需要强制实现抽象方法时用 ABC 和 abstractmethod。仅在方法里抛 NotImplementedError 无法阻止实例化。

### 11.4　魔法方法速查

魔法方法把对象接入语言协议。例如 11.2 的 GradeBook 实现 `__iter__`，因此 `sum(a)` 可直接遍历分数。

| 使用方写法 | 对象提供的协议 |
|---|---|
| `repr(x)`、`str(x)` | `__repr__` 面向调试，`__str__` 面向展示 |
| `x == y`、`hash(x)` | `__eq__`、`__hash__`，参与值比较与哈希容器 |
| `len(x)`、`for item in x`、`x[k]` | `__len__`、`__iter__`、`__getitem__`。未实现 `__bool__` 时，长度为零的对象判假 |
| `x(...)` | `__call__`，有状态对象也可以作为可调用对象使用 |
| `with x as resource` | `__enter__`、`__exit__`，对应第 10 节的资源生命周期 |

### 11.5　可调用对象与策略模式

单操作策略可直接传函数，也可用 `__call__` 让实例携带配置。`Callable[[int], int]` 表示接收并返回整数。

```python
from collections.abc import Callable
from dataclasses import dataclass

@dataclass(frozen=True)
class FullReduction:
    threshold: int
    reduction: int

    def __call__(self, cents: int) -> int:
        return cents - self.reduction if cents >= self.threshold else cents

def checkout(cents: int, policy: Callable[[int], int]) -> int:
    return policy(cents)

discount = FullReduction(10000, 2000)
assert checkout(9999, discount) == 9999
assert checkout(10000, discount) == 8000
assert checkout(10000, lambda x: x * 9 // 10) == 9000
```

`discount(10000)` 会调用该实例的 `__call__`。金额以分为单位，九折后不足一分的部分向下取整。

### 11.6　多重继承与方法解析顺序

Python 允许 `class D(B, C):`。`__bases__` 只列直接基类，`__mro__` 列出属性查找顺序。阅读菱形继承时，先看最终实例所属类的 MRO，再沿该顺序理解每一次 super 调用。

```python
class A:
    def steps(self):
        return ["A"]

class B(A):
    def steps(self):
        return ["B"] + super().steps()

class C(A):
    def steps(self):
        return ["C"] + super().steps()

class D(B, C):
    pass

assert D.__bases__ == (B, C)
assert D.__mro__ == (D, B, C, A, object)
assert B().steps() == ["B", "A"]
assert D().steps() == ["B", "C", "A"]
```

同一份 B.steps 在两次调用中分别接到 A 和 C。若在 B 中写死 `A.steps(self)`，就绕过了 C。协作式多重继承要求各层签名兼容，按约定调用 super。共享少量独立能力可考虑混入类，复杂业务依赖通常更适合组合。

### 11.7　对象生命周期、垃圾回收与特殊方法

容器和闭包都能延长对象寿命。CPython 通常采用引用计数，并辅以循环垃圾收集器。

```python
import gc
import weakref

class Record:
    pass

item = Record()
holder = [item]
ref = weakref.ref(item)          # 弱引用不会让对象保持存活
del item
assert ref() is holder[0]        # 列表仍持有对象
holder.clear()
gc.collect()                     # 演示用，正常业务一般无需手动触发
assert ref() is None
```

`__del__` 是终结方法，执行时机不适合作为关闭文件、提交事务的依据。第 10 章的 with 可以在离开代码块时完成清理。

**运算符重载**把语言操作映射到特殊方法。`a + b` 会尝试左侧的 `__add__`，遇到不支持的类型可返回 `NotImplemented`，让解释器继续尝试其他适用实现。它与抛出 `NotImplementedError` 的含义不同。

```python
from dataclasses import dataclass

@dataclass(frozen=True)
class Point:
    x: int
    y: int

    def __add__(self, other):
        if not isinstance(other, Point):
            return NotImplemented
        return Point(self.x + other.x, self.y + other.y)

    def __str__(self):
        return f"({self.x}, {self.y})"

p = Point(1, 2) + Point(3, 4)
assert p == Point(4, 6)
assert str(p) == "(4, 6)" and repr(p) == "Point(x=4, y=6)"
```

str 用于展示，repr 用于调试。减法、乘法、矩阵乘法分别对应 `__sub__`、`__mul__`、`__matmul__`。

真值判断优先用 `__bool__`，其次是 `__len__`，都没有则通常为真。成年判断用 `person.age >= 18` 更直观。

### 11.8　对象设计 · 类型标注、值相等与可变状态

| 常见理解 | 实际行为与建议 |
|---|---|
| `isinstance(rows, list[int])` 能校验列表元素 | 带参数的泛型不能这样用于运行时检查。先检查 `isinstance(rows, list)`，再用 `all(type(x) is int for x in rows)`。要求非空时另加长度检查 |
| `@dataclass(frozen=True)` 会递归冻结数据 | 它限制字段重新赋值，字段指向的列表仍可修改。不可变记录优先使用元组和不可变成员 |
| 实现 `__eq__` 后对象自然能作为字典键 | 自定义值相等却未定义合适的哈希时，实例通常不可哈希。按稳定的业务 ID 建索引更直接 |
| `self.count += 1` 会修改普通整数类属性 | 从类上读取初始值后，会写入同名实例属性。按具体类统计用 `cls.count += 1`，多个子类共用一个计数时要明确写入哪个类 |

比较 `vars(obj)` 与 `vars(type(obj))` 可排查属性遮蔽。没有实例字典时不能用 `vars(obj)`。

<a id="app-a"></a>

## 附录 A　常用模板 ｜ 复制后可独立运行

A.1 脚本入口 · A.2 日志计时 · A.3 配置校验 · A.4 分批处理 · A.5 目录扫描 · A.6 单元测试

### A.1　脚本入口、命令行参数与退出码

保存为 `scores.py`。运行 `python scores.py 60 80 95 --limit 80`，预期输出 `达标 2/3`。使用 `python scores.py --help` 查看用法。直接运行不带参数时使用演示数据。

```python
import argparse
import sys

def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="统计达标人数")
    parser.add_argument("scores", nargs="*", type=int, default=[60, 80, 95])
    parser.add_argument("--limit", type=int, default=60, help="达标线，默认 60")
    args = parser.parse_args(argv)
    if not 0 <= args.limit <= 100 or any(not 0 <= x <= 100 for x in args.scores):
        print("成绩与达标线必须在 0～100 之间", file=sys.stderr)
        return 1
    count = sum(x >= args.limit for x in args.scores)
    print(f"达标 {count}/{len(args.scores)}")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
```

`main(None)` 读取命令行，测试可传字符串列表。成功返回 0，业务校验失败返回 1，argparse 参数错误默认退出码为 2。

### A.2　日志与同步函数计时装饰器

用 `perf_counter` 测耗时，异常分支记录堆栈后重抛。装饰器原理见 8.5。

```python
import logging
from functools import wraps
from time import perf_counter

log = logging.getLogger(__name__)

def timed(fn):
    @wraps(fn)
    def wrapper(*args, **kwargs):
        start = perf_counter()
        try:
            return fn(*args, **kwargs)
        except Exception:
            log.exception("%s 执行失败", fn.__qualname__)
            raise
        finally:
            elapsed = (perf_counter() - start) * 1000
            log.info("%s 耗时 %.2f ms", fn.__qualname__, elapsed)
    return wrapper

@timed
def total(values):
    return sum(values)

if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(levelname)s %(name)s %(message)s")
    result = total([10, 20])
    assert result == 30
```

在应用入口统一配置日志，库模块只获取记录器。避免在多个调用层重复记录同一异常。此模板测量普通同步函数。对于生成器函数，它只能测到创建生成器的耗时。

### A.3　读取 JSON 配置并校验类型

约定配置根节点为对象，缺少 batch_size 时默认每批 100 条，显式传入 null、布尔值或非正整数都报错。保留文件不存在和 JSON 语法错误，调用方可以分别处理。

```python
import json
from pathlib import Path
from tempfile import TemporaryDirectory

def load_config(path: Path) -> dict:
    with path.open(encoding="utf-8") as f:
        config = json.load(f)
    if not isinstance(config, dict):
        raise ValueError("配置根节点必须是 JSON 对象")
    size = config.get("batch_size", 100)
    if type(size) is not int or size <= 0:
        raise ValueError("batch_size 必须是正整数")
    return {**config, "batch_size": size}

with TemporaryDirectory() as folder:
    path = Path(folder) / "config.json"
    path.write_text('{"name": "成绩导入"}', encoding="utf-8")
    assert load_config(path) == {"name": "成绩导入", "batch_size": 100}
    path.write_text('{"batch_size": false}', encoding="utf-8")
    try:
        load_config(path)
    except ValueError as exc:
        assert "batch_size" in str(exc)
    else:
        raise AssertionError("布尔值不应通过校验")
```

`{**config, "batch_size": size}` 创建新字典并让右侧同名键覆盖左侧值。它只复制最外层，嵌套对象仍共享。

### A.4　分批处理列表、生成器或文件行

`islice(it, size)` 从当前位置最多取 size 项。先取得一次迭代器，再循环取批次，末批不足 size 也会交给调用方。

```python
from itertools import islice

def batches(source, size):
    if type(size) is not int or size <= 0:
        raise ValueError("每批数量必须为正整数")
    it = iter(source)
    while chunk := list(islice(it, size)):
        yield chunk

assert list(batches(range(5), 2)) == [[0, 1], [2, 3], [4]]
assert list(batches([], 2)) == []
assert list(batches((i * i for i in range(4)), 2)) == [[0, 1], [4, 9]]
```

内存优势来自按需取数。若调用方不积攒历史批次，额外空间通常随批大小增长。循环变量在非空循环结束后仍引用末批。校验在首次迭代时执行，`iter(source)` 必须放在循环外，避免重复读取首批。

### A.5　递归扫描目录并排除无关文件

`Path.rglob(pattern)` 递归匹配路径，`is_file()` 排除同名目录，`relative_to(root)` 生成相对路径。排序后返回，方便生成稳定的清单。

```python
from pathlib import Path
from tempfile import TemporaryDirectory

def find_files(root: Path, pattern: str = "*.csv") -> list[Path]:
    if not root.is_dir():
        raise NotADirectoryError(root)
    ignored = {".git", ".venv", "__pycache__"}
    result = []
    for path in root.rglob(pattern):
        relative = path.relative_to(root)
        if path.is_file() and ignored.isdisjoint(relative.parts[:-1]):
            result.append(relative)
    return sorted(result)

with TemporaryDirectory() as folder:
    root = Path(folder)
    for name in ("a.csv", "sub/b.csv", ".venv/demo.csv", "readme.txt"):
        path = root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.touch()
    assert find_files(root) == [Path("a.csv"), Path("sub/b.csv")]
```

返回相对路径后，用 `root / relative` 打开文件。这里过滤的是匹配结果，rglob 仍可能遍历排除目录。大型仓库可用 `os.walk` 并原地修改 `dirs[:]` 来提前剪枝。

<a id="score-tests"></a>

### A.6　标准库单元测试与异常断言

保存为 test_score.py，执行 `python -m unittest -v test_score`。`subTest` 分开报告各组输入的失败。

```python
import unittest

def parse_score(raw: str) -> int:
    value = int(raw)
    if not 0 <= value <= 100:
        raise ValueError("成绩越界")
    return value

class ScoreTests(unittest.TestCase):
    def test_boundaries(self):
        for raw, expected in [("0", 0), (" 60 ", 60), ("100", 100)]:
            with self.subTest(raw=raw):
                self.assertEqual(parse_score(raw), expected)

    def test_out_of_range(self):
        for raw in ("-1", "101"):
            with self.subTest(raw=raw):
                with self.assertRaisesRegex(ValueError, "越界"):
                    parse_score(raw)

    def test_invalid_text(self):
        with self.assertRaises(ValueError):
            parse_score("缺考")

if __name__ == "__main__":
    unittest.main()
```

真实项目把被测函数改为从业务模块导入。unittest 的断言方法在优化模式下仍然执行。

<a id="app-b"></a>

## 附录 B　常用 API 速查

按任务选入口。字符串与切片见 2.4～2.5，容器增删改查见 6.2～6.3，文件模式见 10.1。表中省略导入语句。

### B.1　文本、时间与数据转换

| 任务 | 常用写法 | 返回值或边界 |
|---|---|---|
| 解析、格式化日期 | `datetime.strptime("2025-03-01", "%Y-%m-%d")`、`dt.strftime("%Y%m%d")` | 前者返回 datetime，后者返回字符串。`%m` 是月，`%M` 是分钟 |
| 处理带时区时间 | `datetime.now(timezone.utc)`、`dt.astimezone(timezone.utc)` | 第二种写法用于转换已有时间，建议传入带时区的 dt。`delta.total_seconds()` 返回含天数的总秒数 |
| 提取或替换文本 | `re.findall(r"[0-9]+", text)`、`re.sub(r"\s+", " ", text)` | 前者返回匹配列表，后者返回新字符串。重复使用的模式可先 `re.compile(...)` |
| 读取命名捕获组 | `m = re.fullmatch(r"ID-(?P<num>[0-9]+)", text)` | 匹配失败返回 None，成功后用 `m["num"]` 取字符串 |
| 序列化数据类 | `json.dumps(asdict(obj), ensure_ascii=False, allow_nan=False)` | `asdict` 来自 dataclasses。日期字段需先转成 ISO 字符串，避免无差别使用 `default=str` |
| 描述字典结构 | `User = TypedDict("User", {"id": int, "name": str})` | `typing.TypedDict` 供静态检查，外部输入仍需运行时校验 |

### B.2　集合、迭代与工程工具

| 任务 | 常用写法 | 使用要点 |
|---|---|---|
| 频次排行、分组、滑动窗口 | `Counter(xs).most_common(3)`、`defaultdict(list)`、`deque(maxlen=10)` | 有容量上限的 deque 从右追加时会自动淘汰最左项 |
| 合并与组合 | `chain.from_iterable(rows)`、`product(colors, sizes)` | itertools 提供的迭代器，分别展开一层、生成笛卡尔积 |
| 按连续键分组 | `groupby(rows, key=key_fn)` | 每组返回键和共享底层输入的迭代器。进入下一组前先消费当前组 |
| 固定参数、复用结果 | `partial(int, base=16)`、`lru_cache(maxsize=128)` | functools 中前者生成新调用方式，后者缓存返回对象，见 8.10 |
| 搜索与复制文件 | `root.rglob("*.csv")`、`shutil.copy2(src, dst)` | copy2 尽量保留元数据，可能覆盖目标。筛选目录见 A.5 |
| 移动与打包 | `shutil.move(src, dst)`、`shutil.make_archive("backup", "zip", root_dir=src)` | 目标是已有目录时 move 会移入其中。压缩包放在源目录之外 |
| 按大小滚动日志 | `RotatingFileHandler("app.log", maxBytes=5_000_000, backupCount=3, encoding="utf-8")` | 从 logging.handlers 导入，在入口给记录器添加一次，避免重复输出 |
| HTTP 请求与数据库 | `urlopen(req, timeout=5)`、`con.execute(sql, params)` | 标准库示例见 E.1、E.2 |

<a id="app-c"></a>

## 附录 C　常见误区与排错速查

### C.1　开发中常见的 12 个误区

| 常见错误理解 | 正确理解与推荐写法 | 详见 |
|---|---|---|
| `xs.sort()` 返回排序后的列表 | 原地排序并返回 `None`。需要新列表用 `sorted(xs)` | 6.5 |
| `d.update(other)` 返回合并后的字典 | 原地更新并返回 `None`。需要新字典用 `{**d, **other}`，同名键取后者 | 6.3 |
| `a = b = []` 创建两个列表 | 两个名字指向同一个列表。需要独立列表用 `a, b = [], []` | 2.1 |
| `xs * 3` 会复制列表里的每个对象 | 新列表重复的是元素引用。创建独立行用 `[[] for _ in range(3)]` | 6.6 |
| `if obj` 等同于 `if obj is not None` | 前者判断真值，`0`、`False`、空容器也会被跳过。只排除空值时显式判断 `is not None` | 3.4、4.4 |
| `except Exception` 能捕获所有异常 | `KeyboardInterrupt`、`SystemExit` 等不属于 `Exception`。优先捕获能处理的具体异常 | 7.2 |
| 正则表达式的 `\d` 只匹配 0～9 | Python 的 str 模式默认也匹配其他 Unicode 十进制数字。只接受 ASCII 数字用 `[0-9]` 或 `re.ASCII` | B.1 |
| `datetime.now()` 自动携带本地时区信息 | 默认返回不带时区信息的本地时间。获取带时区的 UTC 时间用 `datetime.now(timezone.utc)` | B.1 |
| 写成 `async def` 就能让同步调用异步执行 | 同步阻塞调用仍会阻塞事件循环。阻塞式 I/O 可用 `await asyncio.to_thread(fn, arg)` | E.4 |
| `requests` 默认设置了请求超时 | 默认不设超时。`timeout=(3, 5)` 分别限制连接和读取等待，不代表整个请求限时 8 秒 | E.1 |
| 退出 `with` 会关闭所有资源 | 退出行为由 `__exit__` 决定。文件会关闭，SQLite 的 `with con` 管理事务，连接需另行关闭 | 10.3、E.2 |
| `pip install` 一定安装到当前项目环境 | 取决于调用的 pip。用目标解释器执行 `python -m pip install 包名`，并核对 `sys.executable` | 1.2、1.6 |

### C.2　按症状排查

| 症状 | 优先检查 | 验证方法 |
|---|---|---|
| `round(2.5)` 得 2 | 中点取偶，Java 的 `Math.round(2.5)` 得 3 | 金额用 Decimal，见 2.3 |
| 文件名删完后缀后少了字符 | `strip` 系列按字符集合裁剪 | 用 `"class.csv"` 验证 `removesuffix`，见 2.8 |
| 开关明明写了 false 却启用 | 非空字符串的真值为真 | 测试 `"0"`、`"false"` 和非法文本，见 2.8 |
| 零值被默认值覆盖 | `or` 同时处理所有假值 | 分别测试缺键、None、0，见 4.4 |
| 第二遍遍历为空 | map、filter 和生成器都可能已耗尽，range 可重复遍历 | 看 `iter(xs) is xs` 是否成立，见 5.3～5.4 |
| 同一个键被分成两组 | itertools.groupby 只合并相邻项 | 用 A、B、A 测试。全局分组可用 6.5 的 defaultdict，或先按相同键排序 |
| 同名函数“重载”后旧调用失效 | 后一次 def 覆盖同名绑定 | 用默认参数或不同函数名。`typing.overload` 只描述静态签名，见 8.1 |
| 不同请求互相影响 | 默认容器、闭包或缓存对象被共享 | 连续调用两次并修改第一次结果，见 8.1、8.3、8.10 |
| Mock 没生效 | 替换了定义位置，调用处仍持有旧引用 | 检查导入语句与默认参数，见 9.6 |
| 文件读取时报已关闭 | 延迟迭代发生在 with 退出后 | 分别测试完整读取与只取第一项，见 10.8 |
| 子类调用了意外的方法 | super 沿实际类型的 MRO 前进 | 查看 `type(obj).__mro__`，见 11.6 |
| 共享计数偶尔不准 | 多步更新缺少同步 | 见 E.3 |
| 调用协程函数后没有结果 | 只创建了协程对象，尚未调度 | 检查是否用了 `await` 或 `asyncio.create_task`，见 E.4 |

<a id="app-d"></a>

## 附录 D　Java 常用写法对照

| Java 中的意图 | Python 写法 | 迁移时留意 |
|---|---|---|
| `Objects.equals(a, b)` | `a == b` | 身份判断用 `is`，主要用于 None 或哨兵对象 |
| `Optional.ofNullable(x).orElse(v)` | `v if x is None else x` | Python 只计算选中的分支，Java 的 orElse 实参会预先求值 |
| `map.getOrDefault(k, v)` | `d.get(k, v)` | 缺键才回退，已有 None 原样返回。昂贵默认值见 6.8 |
| `computeIfAbsent` 后追加 | `groups = defaultdict(list)`，再写 `groups[k].append(x)` | 只在缺键时调用工厂，已有 None 不会被替换 |
| Stream 过滤、映射、收集 | `[f(x) for x in xs if ok(x)]` | 只需逐项消费时用生成器表达式 |
| `Comparator.comparing(...).thenComparing(...)` | `sorted(rows, key=lambda r: (r.team, r.name))` | 元组逐项比较，同键顺序稳定 |
| `String.join(",", parts)` | `",".join(parts)` | 连接整数可写 `",".join(map(str, ids))` |
| `try-with-resources` | `with open(...) as f:` | 对象要支持上下文管理协议，单有 close 方法可用 closing |
| record 与接口 | `@dataclass(frozen=True)`、`Protocol` | 前者浅冻结，后者按结构检查，见 11.1、11.3 |
| JDBC PreparedStatement | `con.execute("… WHERE id = ?", (uid,))` | 占位符风格取决于驱动，单元素元组保留逗号 |
| ExecutorService 提交一批任务 | `ThreadPoolExecutor.map(fn, items)` | 按输入顺序取结果，按完成顺序处理可用 as_completed |

<a id="app-e"></a>

## 附录 E　项目案例 ｜ 数据采集、后端服务与自动化

九个示例均可独立运行，默认无需外部服务。按用途查找案例和 API 见 [1.7 节](#python-uses)，脚本模板见附录 A。

### E.1　HTTP 客户端 · 请求参数、超时与错误分类

把发送请求的函数作为参数，生产调用默认用 urlopen，测试传入模拟对象。HTTP 状态错误、连接问题和响应内容错误分别处理，避免将服务故障当成空数据。

```python
import json
from io import BytesIO
from unittest.mock import Mock
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen

def get_users(base_url, team, *, send=urlopen):
    url = base_url.rstrip("/") + "/users?" + urlencode({"team": team})
    req = Request(url, headers={"Accept": "application/json"})
    try:
        with send(req, timeout=5) as response:
            data = json.load(response)
    except HTTPError as exc:                # HTTPError 是 URLError 的子类
        exc.close()
        raise RuntimeError(f"HTTP {exc.code}") from exc
    except (URLError, TimeoutError) as exc:
        raise ConnectionError("请求未完成") from exc
    if not isinstance(data, list):
        raise ValueError("预期返回用户列表")
    return data

base = "https://example.invalid"
send = Mock(return_value=BytesIO(b'[{"id": 7}]'))
users = get_users(base, "A&B", send=send)
assert users == [{"id": 7}]
req = send.call_args.args[0]
assert req.full_url.endswith("?team=A%26B") and send.call_args.kwargs["timeout"] == 5

for error, expected in [(TimeoutError(), ConnectionError),
                        (HTTPError(base, 503, "Unavailable", {}, None), RuntimeError)]:
    try:
        get_users(base, "A", send=Mock(side_effect=error))
    except expected as exc:
        assert exc.__cause__ is error
    else:
        raise AssertionError("请求失败应向调用方报告")
```

JSON 格式损坏时让 `json.JSONDecodeError` 继续传播。`timeout` 用于阻塞操作，不能保证整个请求在 5 秒内完成。实际服务还需按接口约定校验列表元素。

第三方 requests 默认不设超时。GET 用 `requests.get(url, params=params, timeout=(3, 5))`，POST 用 `requests.post(url, json=data, timeout=(3, 5))`。分别限制连接和读取等待。先 `resp.raise_for_status()`，确认有 JSON 内容后再 `resp.json()`。

### E.2　SQLite · 参数化查询和事务回滚

例子把两条新增放在同一事务中。第二条触发唯一约束时，第一条也应回滚。异常要在事务块外捕获，让上下文管理器看到失败。

```python
import sqlite3
from contextlib import closing

with closing(sqlite3.connect(":memory:")) as con:
    con.execute("CREATE TABLE users (id INTEGER PRIMARY KEY, name TEXT UNIQUE)")
    with con:
        con.execute("INSERT INTO users VALUES (?, ?)", (1, "小林"))
    try:
        with con:
            con.executemany("INSERT INTO users VALUES (?, ?)", [(2, "小陈"), (3, "小林")])
    except sqlite3.IntegrityError:
        pass
    else:
        raise AssertionError("重复姓名应触发唯一约束")

    ids = con.execute("SELECT id FROM users").fetchall()
    assert ids == [(1,)]
    with con:
        con.execute("UPDATE users SET name = ? WHERE id = ?", ("小周", 1))
        row = con.execute("SELECT name FROM users WHERE id = ?", (1,)).fetchone()
        assert row == ("小周",)
        con.execute("DELETE FROM users WHERE id = ?", (1,))
    remaining = con.execute("SELECT id FROM users").fetchone()
    assert remaining is None
```

默认事务设置下，内层 `with con` 负责提交或回滚，外层 closing 负责关闭连接。问号绑定数据值，表名、列名等 SQL 结构应从预先定义的选项中选择。

<a id="file-pool"></a>

### E.3　线程池 · 并行读取，再统一汇总

工作线程独立读取文件，调用线程汇总结果。

```python
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from tempfile import TemporaryDirectory

def count_lines(path):
    with path.open(encoding="utf-8") as f:
        return sum(1 for _ in f)

with TemporaryDirectory() as folder:
    files = [Path(folder) / name for name in ("a.txt", "b.txt")]
    files[0].write_text("甲\n乙\n", encoding="utf-8")
    files[1].write_text("丙\n", encoding="utf-8")
    with ThreadPoolExecutor(max_workers=2) as pool:
        counts = list(pool.map(count_lines, files))
    assert counts == [2, 1] and sum(counts) == 3
```

在启用 GIL 的 CPython 中，线程仍可能在读取与写回之间交替执行。优先像上例一样返回独立结果，再统一汇总。若必须共享更新，所有写入者应用同一把锁保护整个读改写过程。`pool.map` 在取结果时传播任务异常。

### E.4　异步调用 · 创建协程、调度与等待

调用 `async def` 函数得到协程对象。`await` 等待执行结果，`asyncio.gather` 可并发调度多个协程并按传入顺序返回结果。

```python
import asyncio

async def fetch(uid):
    await asyncio.sleep(0)      # 模拟异步操作让出执行权
    return {"id": uid}

async def main():
    rows = await asyncio.gather(fetch(2), fetch(1))
    return [row["id"] for row in rows]

if __name__ == "__main__":
    result = asyncio.run(main())
    assert result == [2, 1]
```

脚本入口用 `asyncio.run(main())`。已有事件循环且支持顶层 await 的 Notebook 用 `await main()`。`async def` 不会把同步调用变成异步。模拟等待用 `await asyncio.sleep(1)`，阻塞式 I/O 可交给 `await asyncio.to_thread(fn, arg)`。

<a id="crawler"></a>

### E.5　爬虫实战 · 采集分页文章并导出 CSV

优先使用获准调用的 JSON 接口（E.1）。静态网页可交给 HTMLParser，它不会执行 JavaScript。下面只请求列表页，提取 `a.post` 的标题与链接，跨页去重后写入 CSV。默认用两页本地 HTML 测试。

```python
import csv
from html.parser import HTMLParser
from pathlib import Path
from tempfile import TemporaryDirectory
from time import sleep
from urllib.parse import urldefrag, urlencode, urljoin, urlsplit
from urllib.request import Request, urlopen

def fetch(url):
    req = Request(url, headers={"User-Agent": "ArticleIndex/1.0"})
    with urlopen(req, timeout=5) as response:
        encoding = response.headers.get_content_charset() or "utf-8"
        return response.read().decode(encoding)

class ArticleParser(HTMLParser):
    def __init__(self, page, articles):
        super().__init__()
        self.page, self.articles = page, articles
        self.href = None
        self.parts = []

    def handle_starttag(self, tag, attrs):
        if tag == "a":
            attr = dict(attrs)
            classes = (attr.get("class") or "").split()
            self.href = attr.get("href") if "post" in classes else None
            self.parts = []

    def handle_data(self, data):
        if self.href:
            self.parts.append(data)

    def handle_endtag(self, tag):
        if tag != "a" or not self.href:
            return
        url = urldefrag(urljoin(self.page, self.href)).url
        title = " ".join("".join(self.parts).split())
        if title and urlsplit(url)[:2] == urlsplit(self.page)[:2]:
            self.articles.setdefault(url, title)
        self.href = None

def crawl(list_url, pages, output, *, get=fetch, delay=1.0):
    articles = {}
    for number in range(1, pages + 1):
        if number > 1:
            sleep(delay)
        page = list_url + "?" + urlencode({"page": number})
        parser = ArticleParser(page, articles)
        parser.feed(get(page))
        parser.close()
    with output.open("w", encoding="utf-8-sig", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["标题", "链接"])
        writer.writerows((title, url) for url, title in articles.items())
    return len(articles)

base = "https://example.invalid/news/"
pages = {
    base + "?page=1": """
        <a class="post hot" href="a">Python <b>入门</b></a>
        <a href="/login">登录</a>""",
    base + "?page=2": """
        <a class="post" href="/news/a#top">重复文章</a>
        <a class="post" href="/news/b">CSV, JSON &amp; XML</a>
        <a class="post" href="https://other.invalid/x">站外链接</a>"""
}
with TemporaryDirectory() as folder:
    output = Path(folder) / "articles.csv"
    count = crawl(base, 2, output, get=pages.__getitem__, delay=0)
    with output.open(encoding="utf-8-sig", newline="") as f:
        rows = list(csv.reader(f))
    assert count == 2
    assert rows == [["标题", "链接"], ["Python 入门", base + "a"],
                    ["CSV, JSON & XML", base + "b"]]
```

**如何换成实际页面**

1. 选择允许采集的公开页面，确认站点使用条款、robots.txt 和频率限制。把 `base` 换成不带查询串的列表地址，按实际页面修改 `page` 参数名和 `post` 类名。
2. 在临时目录代码块外调用 `crawl(base, 2, Path("articles.csv"), delay=2)`。省略 get 即使用真实请求，结果写入当前工作目录，已有同名文件会被覆盖。延迟按站点要求设置。
3. 先跑一页，核对标题、链接和条数。示例假设页面不重定向、链接相对当前页解析。若返回登录页、验证码、403 或 429，应停止采集并检查授权与访问频率。

`urljoin` 可改变域名，示例只收录协议和网络位置一致的结果。去掉页内锚点，保留可能区分文章的查询串。

<a id="office-zip"></a>

### E.6　自动化办公 · 按月打包部门报表

按 `部门/月份.csv` 存放报表。打包时保留部门目录，避免财务和销售的同名文件在解压时互相覆盖。

```python
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile, ZIP_DEFLATED

def archive(root, month):
    target = root / f"{month}.zip"
    files = sorted(p for p in root.glob(f"*/{month}.csv") if p.is_file())
    if not files:
        raise FileNotFoundError(f"{month} 没有报表")
    with ZipFile(target, "x", compression=ZIP_DEFLATED) as z:
        for path in files:
            z.write(path, arcname=path.relative_to(root))
    return target

with TemporaryDirectory() as folder:
    root = Path(folder)
    for dept in ("财务", "销售"):
        (root / dept).mkdir()
        (root / dept / "2025-03.csv").write_text("金额\n100", encoding="utf-8")
    with ZipFile(archive(root, "2025-03")) as z:
        assert set(z.namelist()) == {"财务/2025-03.csv", "销售/2025-03.csv"}
```

实际使用时传入报表根目录和月份。`"x"` 表示只新建，重复归档会抛 FileExistsError，避免覆盖旧包。

<a id="order-api"></a>

### E.7　后端服务 · 查询订单状态

WSGI 应用先匹配路径，再检查方法，最后查订单。未知路径或订单返回 404，方法不支持时返回 405 和 Allow。

```python
import json
from unittest.mock import Mock

orders = {"A01": "已发货"}

def app(environ, start_response):
    parts = environ.get("PATH_INFO", "").split("/")
    if len(parts) != 3 or parts[:2] != ["", "orders"] or not parts[2]:
        start_response("404 Not Found", [])
        return [b""]
    if environ.get("REQUEST_METHOD") != "GET":
        start_response("405 Method Not Allowed", [("Allow", "GET")])
        return [b""]
    key = parts[2]
    if key in orders:
        status, data = "200 OK", {"id": key, "status": orders[key]}
    else:
        status, data = "404 Not Found", {"error": "未找到订单"}
    start_response(status, [("Content-Type", "application/json")])
    return [json.dumps(data, ensure_ascii=False).encode("utf-8")]

for method, path, expected in [
    ("POST", "/unknown", 404), ("POST", "/orders/A01", 405),
    ("GET", "/orders/X", 404), ("GET", "/orders/A01", 200),
]:
    reply = Mock()
    body = b"".join(app({"REQUEST_METHOD": method, "PATH_INFO": path}, reply))
    status, headers = reply.call_args.args
    assert int(status.split()[0]) == expected
    if expected == 405:
        assert dict(headers)["Allow"] == "GET"
    if expected == 200:
        assert json.loads(body)["status"] == "已发货"

```

<a id="sales-chart"></a>

### E.8　数据分析与可视化 · 每日销量趋势图

假设每条记录代表售出一件商品。按日期汇总，补齐零销量日期，再把最大值缩放到 10 格，适合命令行日报。

```python
from collections import Counter
from datetime import date, timedelta

sales = Counter(["2025-03-01", "2025-03-01", "2025-03-03"])
start = date(2025, 3, 1)
days = [(start + timedelta(days=i)).isoformat() for i in range(3)]
peak = max(sales[d] for d in days) or 1
for day in days:
    count = sales[day]
    print(day, count, "█" * round(count * 10 / peak))
```

```text
2025-03-01 2 ██████████
2025-03-02 0
2025-03-03 1 █████
```

`Counter` 对缺失日期返回 0。只有在确认数据采集完整时，才能把缺记录解释为零销量。整段时间都没有销量时，`or 1` 避免除零。

<a id="image-classifier"></a>

### E.9　图像处理与机器学习 · 灰度图块分类

给扫描件预览图做亮度初筛。每个图块用二维灰度值表示，0 为黑、255 为白。先从标注样本计算各类的平均亮度，再把新图块分给亮度最接近的类别。

```python
from statistics import fmean

def brightness(patch):
    return fmean(pixel for row in patch for pixel in row)

samples = {
    "偏暗": [[[20, 40], [30, 30]], [[40, 60], [50, 50]]],
    "明亮": [[[180, 200], [190, 190]], [[200, 220], [210, 210]]],
}
centers = {label: fmean(map(brightness, patches)) for label, patches in samples.items()}

def predict(patch):
    value = brightness(patch)
    return min(centers, key=lambda label: abs(centers[label] - value))

assert centers == {"偏暗": 40, "明亮": 200}
assert predict([[25, 55], [35, 45]]) == "偏暗"
assert predict([[225, 215], [185, 195]]) == "明亮"
```

实际图片可用 `cv2.imread(path, cv2.IMREAD_GRAYSCALE)` 读取并检查 None。均值无法区分亮度相同、纹理不同的图块。

## 复习自测 ｜ 能预测运行结果，再看答案

1. 字典中有 `{"score": 0}`，怎样区分零分、缺键、显式 None？
2. 把 `make_averager()` 放进每次处理单条数据的函数里，为什么均值总等于当前值？
3. 装饰器能正常打印日志，但方法结果变成 None，优先查哪里？
4. 同一批数据先求和再计数，第二次遍历得到零，可能是什么原因？
5. 为何直接运行模块成功，导入时也意外开始读取文件？

<details>
<summary>展开参考答案</summary>

1. 先用 `"score" in d` 判断键存在，再用 `is None` 区分显式空值与零，见 4.4。
2. 每次都创建了新闭包。每个批次只创建一次，见 8.2。
3. 检查内层 return 是否遗漏，以及 finally 是否覆盖结果，见 8.5。
4. 迭代器已耗尽时，在一次遍历里同时累计总和与数量，见 10.4。
5. 导入会执行顶层语句。用入口判断保护读取操作，见 9.2。

</details>
