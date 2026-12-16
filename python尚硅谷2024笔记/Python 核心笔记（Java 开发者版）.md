# 从 Java 到 Python ｜ 尚硅谷 2024 第 1～11 章精编

适合已有 Java 项目经验、想快速读写 Python 的开发者。示例使用 Python 3.10+ 和标准库。每个 Python 代码块都能单独运行，`assert` 给出预期结果，断言通过时本身没有输出。部分案例会打印日志或测试报告。实际业务校验用 `raise`，因为优化模式可以移除断言。

**阅读路线**　先读第 2 章的对象绑定、第 6 章的容器和第 8 章的函数，再用 10.4 的 CSV 导入串起数据转换、异常处理和文件读写。附录 A 提供可独立运行的脚本模板。

| 从 Java 带来的问题 | Python 中先看什么 | 位置 |
|---|---|---|
| 运行时用的是哪套依赖？ | 解释器、虚拟环境、模块缓存 | 1、9 |
| 为什么改了另一个变量？ | 名称绑定、浅拷贝、可变默认值 | 2、6、8.1 |
| 为什么 0 变成了默认值？ | 真值、短路返回值、缺失键 | 3、6 |
| 如何读懂嵌套循环和推导式？ | 过滤、映射、二维列表 | 6.4、6.7 |
| 如何保存状态、给函数统一加日志？ | 闭包、装饰器、包装顺序 | 8.2～8.6 |
| 如何处理坏数据和资源释放？ | 异常链、上下文管理器 | 7、10 |
| DTO、接口、工厂方法怎么写？ | dataclass、Protocol、classmethod | 11 |
| 为什么第二次遍历没有结果？ | 迭代器耗尽、生成器与分批读取 | 5.3、附录 A.4 |
| 如何排查数据错误、验证边界？ | 断点、异常链、表驱动测试 | 7.4、附录 A.6 |
| 如何写一个可重复使用的脚本？ | 参数与退出码、日志计时、配置、批处理、文件扫描 | 附录 A.1～A.5 |
| 代码没报错，为什么结果不对？ | 字符串转换、布尔条件、漏处理元素、字典默认值 | 2.8、3.9、4.4、5.4、6.8 |
| 为什么错误被吞掉、缓存被改了、测试替换没生效？ | 异常边界、共享返回值、导入绑定 | 7.5、8.10、9.6 |

**配套材料**　[尚硅谷旧课](../01-尚硅谷-代码-笔记/) · [Python 入门笔记](../python%20入门/pyhon入门.md) · [原始练习源码](../python%20入门/code/)

## 1　初识 Python ｜ 先确认解释器

### 1.1　解释器、脚本和运行环境

**解释器**是执行 Python 程序的软件。**脚本**是可作为程序入口执行的源码文件。**虚拟环境**为项目提供独立的解释器入口和包安装目录。Java 开发中常检查 JDK 与 classpath，在 Python 中先检查启动命令选择了哪个解释器，以及它从哪里加载模块。

| 命令语法 | 执行规则 | 适用场景 |
|---|---|---|
| `python` | 进入交互式解释器，逐条执行输入 | 临时验证 `7 // 3` |
| `python app.py` | 按文件路径执行脚本，顶层语句从上到下运行 | 单文件程序 |
| `python -m 包名.模块名` | 按模块搜索路径定位入口并执行 | 在项目根目录运行包内模块 |
| `python -c "代码"` | 执行一段命令行传入的源码 | 打印环境信息 |

CPython 通常把源码编译为字节码，再由解释器执行。导入模块时可能在 `__pycache__` 下缓存字节码。排查“终端能跑，IDE 报缺包”，先比较两边的 `sys.executable` 和当前工作目录。

### 1.2　创建隔离环境与安装依赖

在 Windows 项目根目录执行以下 PowerShell 命令。直接指定虚拟环境的解释器，可以省去激活步骤。

```powershell
python --version
python -m venv .venv
.\.venv\Scripts\python.exe -c "import sys, pathlib; print(sys.executable, pathlib.Path.cwd())"
.\.venv\Scripts\python.exe -m pip list
```

- `venv` 隔离项目安装的包。`python -m pip install -r requirements.txt` 用当前解释器安装清单中的依赖。清单能否复现环境取决于是否固定了相关版本。
- REPL 适合验证表达式，脚本适合重复运行。Notebook 会保留之前执行过的变量，验证时重启内核并顺序运行。
- 用冒号和缩进表示代码块，通常每层 4 个空格。`#` 写注释。三引号创建字符串，放在模块、类或函数体开头可作为文档字符串，通过 `help(fn)` 或 `fn.__doc__` 查看。
- 处理用户输入时按目标类型解析，避免用 `eval` 执行输入内容。

### 1.3　缩进、注释与文档字符串

**代码块**是一组由同一条语句控制的代码。Java 用大括号划分代码块，Python 用行首缩进表示归属。同级语句对齐，减少缩进表示离开当前块。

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

```python
from io import StringIO

text = " 3 "                       # 模拟 input() 的返回值
quantity = int(text)
out = StringIO()                   # 让输出可被测试读取
result = print(f"{quantity:04d}", "件", sep="", end="。", file=out)
assert out.getvalue() == "0003件。"
assert result is None
```

Java 的 `println` 默认换行，Python 用 `end=""` 可以取消换行。需要拼接文本时先用 f 字符串生成结果，避免把 print 的返回值当成文本。

### 1.5　Windows 命令行与环境变量

终端先通过 PATH 查找解释器，解释器再通过模块搜索路径加载依赖。排查环境问题时，分开检查这两步。

| 排查的问题 | PowerShell 写法 | 如何读结果 |
|---|---|---|
| 当前目录下有什么文件？ | `Get-Location`、`Get-ChildItem -Force` | 对应 CMD 的 `cd`、`dir /a` |
| 如何进入带空格的目录？ | `Set-Location -LiteralPath '.\python 入门'` | 单引号保留路径中的空格，`..` 表示上级目录 |
| 输入 python 会启动谁？ | `Get-Command python -All` | 检查命令解析结果，再用 `sys.executable` 确认实际进程 |
| 系统从哪些目录找可执行文件？ | `$env:Path -split ';'` | Windows 的 PATH 通常用分号分隔，目录顺序影响查找 |
| Python 从哪里找模块？ | `python -c "import sys; print(sys.path)"` | 导入查找位置与可执行文件搜索路径用途不同 |

**环境变量**是进程可读取的键值配置。子进程通常继承启动时父进程的环境。导入 `os` 后，`os.environ.get("DATA_DIR", "data")` 在变量缺失时返回默认目录。

相对路径从进程当前工作目录解析。即使通过绝对路径启动另一个目录里的脚本，通常也不会自动切换工作目录。脚本旁的资源目录可写成 `Path(__file__).resolve().parent / "data"`。

### 1.6　排错技巧 · 在出错的进程里检查环境

| 现象 | 先检查什么 |
|---|---|
| 终端能导入，IDE 报 `ModuleNotFoundError` | 在两边分别输出 `sys.executable`。用出错环境的解释器执行 `python -m pip show 包名`，核对安装位置 |
| 明明写了保存操作，优化运行时却没有文件 | `assert save(data)` 在 `python -O` 下整句可能被移除。把调用单独写为 `ok = save(data)`，失败时显式抛异常 |
| `TypeError: 'list' object is not callable` | 若出错行是 `list(items)`，检查前面是否写了 `list = []`。变量改成 `rows` 等业务名称，交互环境还要清除旧绑定 |

调试文本时用 `print(f"{raw=!r}")` 同时显示变量名和带引号的值，能分辨 `None`、`"None"`、空串和尾部换行。避免直接打印含口令或个人信息的原始数据。

## 2　变量与简单类型 ｜ 名称绑定到对象

### 2.1　变量、对象与类型标注

**变量**是指向对象的名字，**对象**有身份、类型和值。类型决定对象支持哪些操作，可变性决定对象创建后能否原地改变其内容。

| 语法 | 含义 | 示例 |
|---|---|---|
| `名字 = 表达式` | 计算右侧并建立或替换绑定 | `user_id = 42` |
| `名字: 类型 = 初始值` | 添加类型标注并赋值 | `user_id: int = 42` |
| `名字: 类型` | 仅标注，尚未绑定值时直接读取会报错 | `nickname: str` |
| `type(x)`、`isinstance(x, T)` | 分别获取实际类型、检查是否属于指定类型或其子类 | `isinstance(3, (int, float))` 返回 True |

标识符可含字母、数字和下划线，不能以数字开头，也不能使用保留关键字。名称区分大小写。变量和函数常用 `snake_case`，类名用 `PascalCase`，模块常量用 `MAX_SIZE`。常量大写是一种约定，运行时仍允许重新赋值。

Java 的 `var` 仍有静态类型。Python 中 `x = 1` 后可以再写 `x = "1"`，每个对象本身仍有明确类型，`"1" + 1` 会抛出 `TypeError`。类型标注供 IDE 和检查器使用，解释器通常不会据此校验实参。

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

**类型转换**根据源值构造目标类型的值。它不会改变原变量的绑定，只有把返回值重新赋给变量，后续读取才会得到转换结果。

| 语法 | 结果 | 易错点 |
|---|---|---|
| `int("-12")`、`int(-2.9)` | -12、-2 | 浮点转整数向零截断。`int("2.9")` 会抛 ValueError |
| `float("1.5e2")` | 150.0 | 支持科学计数法 |
| `str(12)`、`bool("0")` | `"12"`、True | bool 做真值判断，不解析业务上的真假字符串 |
| `bin(10)`、`oct(10)`、`hex(10)` | `"0b1010"`、`"0o12"`、`"0xa"` | 返回带前缀的字符串，`int("0xa", 0)` 可按前缀还原 |

```python
from math import ceil, floor, isclose

raw = "12"
assert int(raw) + 1 == 13 and raw == "12"
assert (int(-2.9), floor(-2.9), ceil(-2.9)) == (-2, -3, -2)
assert isclose(0.1 + 0.2, 0.3)
```

### 2.3　金额计算与舍入规则

单价 10.5 元，重量 7.5，结算时减 5 元。类似 Java 的 BigDecimal，用十进制字符串构造金额，再按分舍入。

```python
from decimal import Decimal, ROUND_HALF_UP

price, weight = Decimal("10.5"), Decimal("7.5")
due = (price * weight - Decimal("5")).quantize(
    Decimal("0.01"), rounding=ROUND_HALF_UP
)
assert f"应付 {due:.2f} 元" == "应付 73.75 元"
assert round(2.5) == 2 and round(3.5) == 4
```

`round` 正好遇到中点时取偶数。`Decimal(0.1)` 会带入已有的浮点误差。`:.2f` 控制显示位数，业务舍入规则应单独指定。

### 2.4　字符串、切片与编码

**字符串**是不可变的 Unicode 码点序列。单引号和双引号都可定义字符串。Python 没有独立的 char 类型，`"abc"[0]` 得到长度为 1 的字符串。与 Java 的 UTF-16 代码单元索引不同，Python 的字符串索引按 Unicode 码点计算。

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

切片 `s[start:stop:step]` 左闭右开，`s[-1]` 取末项。索引越界抛异常，切片会截到可用范围。`split()` 合并连续空白，`split(",")` 保留相邻逗号间的空字段。`strip("ab")` 从两端移除属于字符集合的字符，精确删除前缀用 `removeprefix`。查找失败时 `find` 返回 -1，`index` 抛 `ValueError`，仅判断存在用 `in`。

### 2.6　字面量、对象身份与进制

**字面量**是直接写入源码的值，例如 `123`、`0xff`、`"abc"`、`True`。对象身份由 `id(x)` 表示，在对象存活期间唯一且稳定。课件里的十六进制地址是示意，代码中用 `is` 比较身份。对象被回收后，旧 id 可能被其他对象复用。

**进制**决定数字如何书写。同一整数的二进制、八进制和十六进制写法可混合计算。1 字节等于 8 位，十六进制的一位正好对应 4 个二进制位。Unicode 为字符分配码点，UTF-8 规定如何把码点编码成字节。

```python
assert 0b1111_1111 == 0o377 == 255 == 0xff
assert f"{10:08b}" == "00001010"
assert f"{255:02X}" == "FF"
assert ord("中") == 0x4E2D and chr(0x4E2D) == "中"
assert "中".encode("utf-8").hex() == "e4b8ad"
```

数字字面量中的下划线用于分组，`1_000_000` 等于一百万。除了 int 和 float，Python 还内置复数 complex，用 j 表示虚部。令 `z = 3 + 4j`，则 `z.real` 为 3.0，`z.imag` 为 4.0，`abs(z)` 为 5.0。复数没有默认的大小排序，按模排序可指定 `key=abs`。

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

```python
import math

assert ("%.2f" % 2.5) == "{:.2f}".format(2.5) == f"{2.5:.2f}"
assert "JaVa".casefold() == "java"
assert type(pow(2, 5)) is int and type(math.pow(2, 5)) is float
assert pow(2, 5, 7) == 4           # 等价于 (2 ** 5) % 7
assert math.sqrt(64) == 8.0
```

原课数字示例中 `from math import *` 会让同名的 math.pow 遮住内置 pow。显式写 `import math` 能保留两种调用方式。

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

先读一行代码 `total = price * count + fee`。等号右边是**表达式**，求值后得到一个结果。`price` 和 `count` 是乘法的**操作数**，`*` 是**运算符**。先算乘法，再加上 fee，最后把结果赋给 total。

下面的语法表中，`a`、`b`、`x` 代表可以替换的值或表达式。运算符的含义也取决于操作数类型，例如 `2 + 3` 得到整数 5，`"2" + "3"` 得到字符串 `"23"`。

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

**为什么 `-7 % 3` 得到 2？** Java 的整数除法向零截断，`-7 / 3` 得到 -2，余数为 -1。Python 的 `-7 // 3` 向下取整得到 -3。根据 `被除数 = 商 × 除数 + 余数`，代入得到 `-7 = (-3) × 3 + 2`。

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

普通赋值 `=` 是语句，`if n = len(rows):` 会报语法错误。海象运算符 `:=` 可以嵌入表达式，但左边只能是一个名字。注意括号位置，`if n := len(rows) > 0:` 会把比较结果 `True` 赋给 n。

### 3.3　比较运算符与身份运算符

| 语法 | 判断内容 | Java 对照 |
|---|---|---|
| `a == b`、`a != b` | 两个值是否相等、是否不等 | 对象的值比较可类比 `equals` |
| `a < b`、`a <= b`、`a > b`、`a >= b` | 小于、小于等于、大于、大于等于 | 与 Java 数值比较写法相同 |
| `a is b`、`a is not b` | 两个名字是否指向同一对象、是否指向不同对象 | 类似 Java 对象引用的 `==`、`!=` |

```python
a, b = [90], [90]
c = a
assert a == b and a is not b     # 内容相同，分别创建
assert a is c                    # 同一对象
score = 85
assert 0 <= score <= 100
assert "10" < "2"                # 字符串按字典序比较
assert int("10") > int("2")
```

- **链式比较**。`low <= x < high` 相当于 `low <= x and x < high`，但中间的 x 只求值一次。第一段为假时，后一段跳过。数学区间左闭右开可直接这样写。
- **类型不同**。`"3" == 3` 得到 False，`"3" < 3` 会抛出 TypeError。用户输入的数字文本应先转换再比较。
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

```python
score = 75
level = "及格" if score >= 60 else "未及格"
assert level == "及格"

timeout = 0                     # 0 表示不等待，None 才表示未设置
assert (timeout or 30) == 30    # 误把有效的 0 换成默认值
effective = 30 if timeout is None else timeout
assert effective == 0
```

选择默认值时，先看业务是否允许 0、空字符串或空列表。所有假值都要替换时用 `x or default`，只在缺少值时替换用 `default if x is None else x`。

### 3.6　成员运算符 ｜ 判断是否包含

**语法**　`元素 in 容器` 判断存在，`元素 not in 容器` 判断不存在，结果均为布尔值。注意把待查元素写在左边。

```python
assert "tho" in "Python"              # 字符串查连续子串
assert "Py" not in ["Python", "Java"] # 列表查完整元素
assert 90 in {75, 90, 95}             # 集合查元素
scores = {"小林": 90}
assert "小林" in scores               # 字典默认查键
assert 90 not in scores
assert 90 in scores.values()          # 显式查值
assert ("小林", 90) in scores.items() # 查键值对
```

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

**实战读法**　遇到 `not disabled and score >= 60 or admin`，先按优先级补成 `((not disabled) and (score >= 60)) or admin`。此时只要 admin 为真，整个条件就成立。若要求禁用状态对管理员也生效，应写成 `not disabled and (score >= 60 or admin)`。括号直接表达了规则适用的范围。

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

多个独立 `if` 可同时命中。`if / elif / else` 只走首个匹配分支。区间直接写 `0 <= score <= 100`，中间表达式只求值一次。

### 4.2　案例 · 成绩分级和边界测试

```python
def grade(score):
    if not 0 <= score <= 100:
        raise ValueError("成绩越界")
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

当 score 为 90 时，两个下限条件都为真。若先写 `score >= 60`，90 分就会提前落入“及格”。若希望同时打上“已通过”和“优秀”两个标签，应分别用两个 if 收集结果。

### 4.3　结构化模式匹配

**模式**描述数据应具备的形状，并可从中绑定变量。`match 表达式:` 先计算一次待匹配对象，下面依次写 `case 模式 if 守卫条件:`。模式成功后才计算可选的守卫，守卫为假就尝试下一项。没有命中且没有兜底时，整个语句结束。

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

**循环**让一段代码重复运行。每次执行循环体称为一轮迭代。`while` 在每轮之前检查条件，`for` 在每轮开始时从可迭代对象取下一项。两者都可能一次也不执行。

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

`else` 与 for 对齐，表示“找完整个序列都没有 break”。`zip(strict=True)` 在取值时才检测长度，提前 break 可能使末尾的长度差异未被发现。必须预先验证两个列表等长时，先比较 len。

### 5.3　可迭代对象、迭代器与生成器

| 概念 | 语法与返回值 | 生命周期 |
|---|---|---|
| 可迭代对象 | `iter(xs)` 获取迭代器 | 列表每次都可创建新迭代器 |
| 迭代器 | `next(it, default)` 取下一项，耗尽后返回给定默认值 | `iter(it)` 返回它自身，当前位置不会重置 |
| 生成器 | `yield 值` 暂停并交出一个值，`(表达式 for x in xs)` 创建生成器表达式 | 是一种迭代器，继续取值才恢复执行 |

用 Java 的 Iterable 和 Iterator 理解前两者。`iter(xs)` 取得迭代器，`next(it)` 取下一项，耗尽抛 `StopIteration`。`for` 自动处理结束信号。包含 `yield` 的普通函数调用后返回生成器，首次取值才进入函数体，每次暂停都会保留局部状态。

```python
def factorials(n):
    product = 1
    for i in range(1, n + 1):
        product *= i
        yield product

it = factorials(4)
assert next(it) == 1
assert list(it) == [2, 6, 24]
assert list(it) == []
assert sum(factorials(4)) == 33
```

生成器和 Stream 都要留意一次性消费。再次遍历已耗尽的生成器只会得到空结果。要多次使用，可重新创建或在数据量可控时转为列表。

**嵌套循环**中，外层每取一项，内层就按自己的规则遍历。`break` 只退出最近一层。第 6.7 节用二维列表演示两层循环如何对应推导式。

### 5.4　遍历陷阱 · 漏删元素和重复消费

**边遍历边删除**会使后面的元素向前移动，迭代器仍继续向后走。例如对 `[0, 0, 1]` 逐项执行 `if x == 0: xs.remove(x)`，第二个零就会被跳过。需要保留原列表身份时，用切片一次替换内容。

```python
xs = [0, 0, 1, 2]
alias = xs
xs[:] = [x for x in xs if x != 0]
assert alias is xs and alias == [1, 2]

it = iter([10, 20, 30])
assert 20 in it
assert list(it) == [30]       # 成员测试已经消费到 20
```

- 不需要保留旧引用时，直接赋给新变量即可。对字典批量删键，可遍历 `list(d)` 或用字典推导式构造结果。
- 找首个匹配项用 `next((x for x in xs if 条件), None)`。只判断存在性用 `any(...)`，无需先建完整列表。两者都可能提前结束，别依赖它们执行所有元素的副作用。

## 6　组合数据类型 ｜ 按访问方式选容器

### 6.1　序列、映射与集合

**容器**把多个对象组织在一起。序列按位置访问，允许重复。映射通过唯一的键查找值。集合记录互不重复的元素，适合判断归属和执行集合运算。选择时先考虑是否需要顺序、是否允许重复、是否要原地修改。

| 类型 | 常见用途 | 操作与边界 |
|---|---|---|
| `list` | 类似 ArrayList，可变序列 | `append(x)` 加一项，`extend(xs)` 逐项追加，`pop()` 移除并返回末项。频繁从队首取用 `collections.deque.popleft()` |
| `tuple` | 固定结构、返回多个值 | 单元素写 `(x,)`。元素引用固定，内部列表仍可修改 |
| `dict` | 按插入顺序遍历的映射 | `d[k]` 缺键抛 `KeyError`，`d.get(k, default)` 仅在缺键时返回默认值。`items()` 遍历键值对 |
| `set` | 去重、成员检测、集合运算 | 空集为 `set()`，`{}` 是字典。交集 `a & b`，差集 `a - b`，并集 `a.union(b)`。删除不存在的元素时 `discard` 不报错 |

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
assert xs.pop(1) == 3           # 删掉索引 1 的元素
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

**推导式**把遍历、筛选、映射写在一个表达式里。读 `[表达式 for x in 来源 if 条件]` 时先看 for 从哪里取值，再看 if 保留哪些元素，最后看最左侧如何转换。类似 Java Stream 的 filter、map 和收集操作。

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

`Counter` 避免每个分数都重新扫描列表。`defaultdict(list)` 在下标读取缺键时创建新列表，`get` 不触发工厂。`sorted` 返回新列表，排序稳定，平分保留输入顺序。`list.sort()` 修改原列表并返回 `None`。

### 6.6　浅拷贝与深拷贝 ｜ 二维列表为什么会整列一起变？

**浅拷贝**新建外层容器并复用元素引用。**深拷贝**递归复制嵌套对象，并记录已经复制过的对象，所以原来共享的子对象在副本内部仍可能共享。要得到彼此独立的行，应在初始化时分别创建。

```python
bad = [[0] * 3] * 2
bad[0][1] = 9
assert bad[1][1] == 9             # 同一个行对象被引用两次
grid = [[0] * 3 for _ in range(2)]
copy = grid.copy()
copy[0][1] = 9
assert grid == [[0, 9, 0], [0, 0, 0]]
```

列表乘法重复引用。推导式为每行创建新列表，但 `copy()` 或 `[:]` 只复制最外层。二维数字表可用 `[row.copy() for row in grid]`，需要递归复制嵌套对象时再考虑 `copy.deepcopy`。

用一个实验区分“与原表隔离”和“副本内各行独立”。

```python
from copy import deepcopy

original = [[0]] * 2
clone = deepcopy(original)
clone[0][0] = 9
assert original == [[0], [0]]      # 副本与原表隔离
assert clone == [[9], [9]]         # 副本内两行仍然共享
assert clone[0] is clone[1]
```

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

**高频误解**　`cache.get(key, load())` 即使命中也会执行 load，因为调用方法前已经计算了实参。`setdefault(key, load())` 同样如此。与 Java 的 `computeIfAbsent` 对照，Python 这里接收的是已经算出的值。昂贵操作应放在缺键分支。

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

assert lookup("A") is None
assert lookup("B") == lookup("B") == "b"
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

- `else` 仅在 try 正常走到末尾时执行，里面抛出的异常不会被同组 except 捕获。缩小 try 范围能避免误吞后续逻辑的错误。
- `except` 中单写 `raise` 原样重抛。`raise ... from exc` 建立异常链。看 traceback 先读末行，再沿调用栈定位自己的代码，有异常链时回看原始原因。
- `finally` 适合清理，避免在其中 return 覆盖原结果或压掉异常。文件等资源优先用 `with`。避免裸 `except:`，它连用户中断也会捕获。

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

1. 在 PyCharm 给 `result.append(...)` 所在行设置条件断点 `line_no == 2`。使用终端时，可在 try 前临时加入 `if line_no == 2: breakpoint()`。
2. 查看 `repr(raw)`、`raw.strip()` 和 `result`，此时分别为 `'  '`、`''` 和 `[90]`。调试器中单步越过该行就会进入异常分支。
3. 与调用方约定空白行应跳过还是报错，再把选择写成测试。真实导入若含敏感字段，错误信息只记录行号和字段名。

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

```python
def discount(price: int, rate: float = 0.8) -> float:
    return price * rate

calculate = discount
assert calculate(100) == 80.0
assert discount(rate=0.5, price=100) == 50.0
```

`calculate = discount` 绑定函数对象，`calculate(100)` 才执行函数体。位置实参按顺序匹配，关键字实参按名字匹配。同一形参不能被赋值两次，例如 `discount(100, price=90)` 会抛 TypeError。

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
assert add(1, given) is given and given == [1]
assert add(2) == [2] and add(3) == [3]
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
assert [a(50), a(30), a(10)] == [50, 40, 30]
assert b(100) == 100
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
assert [avg(x) for x in (50, 30, 10)] == [50, 40, 30]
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

左边三个函数都在**调用时**读取同一个 i，循环结束时它等于 2。右边 `i=i` 左侧是形参，右侧在**定义时**取当前对象作为默认值。这和可变默认参数是同一条规则。默认值保存引用，后续修改可变对象仍然可见。若回调框架会传入位置参数，考虑用外层工厂 `def bind(i): return lambda: i`，避免默认值被覆盖。

### 8.5　装饰器 ｜ 从课堂的开始、结束日志推导 @

**装饰器**是一种可调用对象。它接收被装饰的函数或类，返回一个对象供原名称使用。常见做法是返回一个包装函数，在调用业务逻辑前后执行额外操作。

| 写法 | 等价关系与用途 |
|---|---|
| 在函数定义上方写 `@deco` | 定义完成后执行相当于 `f = deco(f)` 的绑定 |
| 写 `@deco("参数")` | 先用参数生成装饰器，再把函数交给它 |
| 上方写 `@a`，下方写 `@b` | 包装结果相当于 `f = a(b(f))` |
| 在类定义上方写 `@deco` | 装饰器接收类对象，例如第 11 章的 dataclass |

先去掉语法糖。目标是让加法执行前后都有记录，同时保留返回值、关键字参数和异常行为。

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
assert add(2, b=3) == 5
assert add.__name__ == "add" and add.__wrapped__ is original
```

把最后的手动包装换成在原定义上方写 `@begin_end`，即可得到相同的包装效果。两种写法选一种，同时使用会记录两遍。

| 时刻 | 实际发生的事 |
|---|---|
| 执行函数定义 | `begin_end` 收到原函数，创建并返回 wrapper。wrapper 通过闭包记住 fn |
| 调用 `add(2, b=3)` | 进入 wrapper，`args == (2,)`，`kwargs == {"b": 3}` |
| 调用原函数 | 展开参数，得到 5，finally 打印结束，然后调用方收到 5 |
| 原函数抛异常 | finally 仍执行，异常继续向外传播。“结束”只表示退出，不能当成成功 |

**和 Spring AOP 的联系**　包装逻辑类似 around advice。Python 的 `@` 会直接调用装饰器，把返回对象绑定给函数名，无需容器扫描。调用事先保存的 original 会绕过这层包装。Java 注解本身提供元数据，具体行为取决于处理它的工具或框架。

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
assert divide(6, 2) == 3
assert events == ["进入 A", "进入 B", "业务", "退出 B", "退出 A"]
events.clear()
try:
    divide(1, 0)
except ZeroDivisionError:
    assert events[-2:] == ["退出 B", "退出 A"]
else:
    raise AssertionError("异常应继续传播")
```

记住三个输入和三个输出。`trace(label)` 接收配置，返回装饰器。`decorate(fn)` 接收函数，返回包装函数。`wrapper(*args, **kwargs)` 接收业务参数，返回业务结果。装饰器表达式从上往下求值，包装从下往上应用，最终结构为 `A(B(原函数))`。

**顺序会改变业务含义。** 把日志放在缓存外层，每次调用都会记录。放在缓存内层，只在缓存未命中并真正计算时记录。同步包装器直接调用 `async def` 只会得到协程对象，若要统计异步执行耗时，包装器也要用 `async def`，并在 try 中 `return await fn(*args, **kwargs)`。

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
assert reduce(lambda total, n: total + n, squares, 0) == 10000
assert list(squares) == []       # 已被 reduce 消费
```

`[x*x for x in xs if x > 0]` 直接得到列表，`sum(x*x for x in xs if x > 0)` 逐个消费。通用折叠可用 `functools.reduce`，求和、乘积优先看 `sum`、`math.prod`。

**递归**指函数在求解时直接或间接调用自身。先确定无需再调用的终止条件，再保证每次调用都向它靠近。以下例子还会用到缓存装饰器，观察它如何减少重复调用。

每步走 1 或 2 级，到达 n 的最后一步来自 n−1 或 n−2。约定零级台阶有一种走法，即什么都不做，这样两级自然得到两种。以下只接受非负整数。

```python
from functools import cache

@cache
def ways(n: int) -> int:
    if n < 0:
        raise ValueError("台阶数不能为负")
    if n < 2:
        return 1
    return ways(n - 1) + ways(n - 2)

def iterative(n):
    if n < 0:
        raise ValueError("台阶数不能为负")
    a, b = 1, 1
    for _ in range(n):
        a, b = b, a + b
    return a

assert ways(10) == iterative(10) == 89
assert ways.cache_info().hits > 0
```

递归调用时名字 ways 已经指向缓存包装器，所以子问题也命中缓存。`@cache` 要求参数可哈希，缓存无容量上限，可用 `cache_clear()` 清空。缓存减少重复计算，递归深度依然随 n 增长。迭代版只保留相邻两项，适合较大的 n。

### 8.8　常用内置函数与空输入

| 语法 | 返回值与边界 |
|---|---|
| `any(可迭代对象)` | 遇到首个真值就返回 True，空输入返回 False |
| `all(可迭代对象)` | 遇到首个假值就返回 False，空输入返回 True |
| `next(迭代器, 默认值)` | 取下一项，耗尽时返回默认值。省略默认值会抛 StopIteration |
| `max(xs, key=函数, default=None)` | 按键返回最大元素本身，并列时返回首个，空输入用默认值。min 同理 |
| `sum(xs, start)` | 从 start 开始累加，省略时从 0 开始 |

**案例 · 审核成绩单**。要求至少提交一条且全部及格。Java Stream 中的 anyMatch、allMatch、filter 加 findFirst 可以分别用以下写法表达。

```python
def review(rows):
    passed = bool(rows) and all(score >= 60 for _, score in rows)
    first_fail = next((name for name, score in rows if score < 60), None)
    best = max(rows, key=lambda row: row[1], default=None)
    return passed, first_fail, best

assert all([]) and not any([])
assert review([]) == (False, None, None)
assert review([("甲", 0), ("乙", 95), ("丙", 95)]) == (False, "甲", ("乙", 95))
```

这里约定 rows 是列表，会重复遍历。传入生成器时，即使它没有元素，`bool(rows)` 通常也为真，而且前一次查询会消费数据。只能读一遍的数据应在同一个循环里维护各项结果。

### 8.9　查看命名空间与函数文档

`globals()` 返回当前模块的全局命名空间，`locals()` 给出当前局部名称的映射。它们适合观察变量来源。在函数体中应直接赋值修改局部变量，不依赖修改 locals 返回的字典生效。

```python
course = "Python"

def describe(course):
    """依次给出形参和模块中同名变量的值。"""
    return locals()["course"], globals()["course"]

assert describe("Java") == ("Java", "Python")
assert "形参" in describe.__doc__
```

参数遮住了模块同名变量，直接读 course 会得到 Java。排查同名函数时还可查看 `fn.__module__`、`fn.__qualname__`，交互环境里用 `help(fn)` 阅读签名和文档。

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

**模块**是有独立命名空间的代码单元。**包**是可以包含子模块的模块。**分发包**是 pip 安装的项目，安装名和 import 名可能不同。与 Java 的 import 相比，Python 的 import 是可执行语句，查找并加载模块后会在当前作用域绑定名称。

| 语法 | 当前作用域获得的名字 | 调用示例 |
|---|---|---|
| `import math` | 模块对象 math | `math.sqrt(9)` |
| `import math as m` | 模块的本地别名 m | `m.sqrt(9)` |
| `from math import sqrt` | 模块中的函数 sqrt | `sqrt(9)` |
| `from math import sqrt as root` | 函数的本地别名 root | `root(9)` |
| `from .stats import average` | 当前包的 stats 模块中的 average | `average(stream)` |

```python
import math
import math as m
from math import sqrt as root

assert m is math
assert root is math.sqrt
assert root(9) == 3.0 and "sqrt" in dir(m)
```

### 9.2　包的目录结构、模块缓存与入口

一个 `.py` 文件通常对应一个模块。常规包是带 `__init__.py` 的目录，也有可省略该文件的命名空间包。可把项目组织成下面这样。

```text
project/
    grades/
        __init__.py
        stats.py
        main.py
```

在 `main.py` 中用 `from .stats import average`，从 project 目录执行 `python -m grades.main`。直接运行 `python grades/main.py` 时，解释器可能缺少解析相对导入所需的包上下文。

- 首次导入通常执行模块顶层语句，后续按模块名从 `sys.modules` 复用。函数定义、默认值求值和装饰器应用都可能在导入阶段发生。避免顶层直接读文件、连接服务或启动任务。
- `import stats as st` 后通过 `st.average` 访问当前属性。`from stats import average` 将当时的对象绑定到本地名，之后模块重新赋值不会自动更新这个名字。避免 `import *`。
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

**标准库**随 Python 发行，通常直接导入。**第三方库**由独立项目提供，需要安装到当前解释器使用的环境中。定位导入错误时，先分清 `ModuleNotFoundError`（模块找不到）和 `ImportError` 中的 `cannot import name`（指定名称导入失败）。

| 原课标准库 | 常用入口 |
|---|---|
| `re` | `search` 查首个命中，`match` 从开头匹配，`fullmatch` 要求完整匹配。原始字符串 `r"\d+"` 减少反斜杠转义 |
| `random`、`math` | `choice` 从非空序列抽取，`randint(a, b)` 包含两端。`ceil` 向上取整，`floor` 向下取整 |
| `time`、`datetime` | `time.time()` 取时间戳，`perf_counter()` 的差值测耗时，日期运算用 `date`、`timedelta` |
| `turtle`、`socket` | 前者用于绘图练习。后者提供套接字接口，TCP 是字节流，一次读取可能只得到部分消息 |

### 9.4　自定义模块、包的导出与运行环境

拆分文件时，明确模块对外提供哪些名字，以及哪些代码只应在直接运行时执行。

| 写法 | 使用场景 |
|---|---|
| `import tool` 后调用 `tool.max_num(1, 5, 10)` | 保留名称来源。最大值实现可直接用 `return max(a, b, c)`，处理并列值 |
| 在 `hello/__init__.py` 中写 `from .a import greet` | 包初始化时将子模块函数公开为 `hello.greet`。仅导入包不保证自动加载全部子模块 |
| `__all__ = ["greet"]` | 定义星号导入时公开的名称，无法阻止显式访问其他名字 |
| `sys.argv[1:]`、`sys.platform` | 查看入口名之后的参数列表、平台标识。参数解析见 A.1 |
| `sys.modules.get("math")`、`pprint.pformat(obj)` | 检查已加载模块、将嵌套数据排版成便于调试的字符串 |

第三方库示例 `import numpy as np` 需要先在目标环境执行 `python -m pip install numpy`。排查安装位置用 `python -m pip show numpy`，可与 `sys.executable` 交叉核对。本文的可执行示例均使用标准库。

### 9.5　外部程序调用 · 读取输出与退出状态

入门目录的 cmd_run.py 使用 `os.popen` 逐行监听持续运行的命令。若只需执行一次并拿回结果，使用 `subprocess.run` 可以同时处理标准输出、错误输出、超时和退出码，类似 Java ProcessBuilder。这里用本机解释器作为子进程，不依赖网络。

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

参数列表逐项传递，含空格的路径也作为一项。`check=True` 把非零退出码转成异常，超时会抛 `TimeoutExpired`。这里的 `-c` 仅演示固定源码，不要将外部输入当作源码。连续输出可改用 `Popen` 迭代 stdout，同时安排进程停止和等待退出，避免无限积累输出。

### 9.6　测试技巧 · 替换代码实际查找的名称

假设 orders.py 里写了 `from pricing import quote`，模块导入时已将函数绑定到 `orders.quote`。之后只修改 `pricing.quote`，orders 中已有的绑定仍指向原函数。使用 `unittest.mock.patch` 时，先看调用处如何取到对象。

| orders.py 中的写法 | 调用处 | 测试中应替换的位置 |
|---|---|---|
| `from pricing import quote` | `quote(item)` | `patch("orders.quote")` |
| `import pricing` | `pricing.quote(item)` | `patch("pricing.quote")`，通过模块属性查找 |
| `from pricing import quote as get_price` | `get_price(item)` | `patch("orders.get_price")` |

以上假设模块位于顶层，包内模块要写完整导入路径。若写成 `def total(item, lookup=quote):`，默认值在定义时已经保存。测试时直接传入 `lookup=fake_quote` 更清楚，也无需改动模块全局状态。

## 10　文件与 I/O ｜ 用 CSV 成绩表验证前面的知识

### 10.1　路径、文件对象与打开模式

**路径**描述文件的位置。**文件对象**是打开后得到的读写接口，内部维护当前位置。**文本流**按编码在字节与 str 之间转换，**二进制流**直接读写 bytes。Java 中可分别类比 Reader/Writer 和 InputStream/OutputStream。

**语法**　`open(路径, mode="r", encoding="utf-8")` 或 `路径对象.open("r", encoding="utf-8")` 返回一个打开的文本文件对象。二进制模式写作 `open(路径, "rb")`，不传 encoding。

`Path("data.csv")` 相对当前工作目录解析。若资源与脚本同目录，脚本里可用 `Path(__file__).resolve().parent / "data.csv"`。交互环境中可能没有 `__file__`。

| 操作 | 行为 |
|---|---|
| `r`、`w`、`a`、`x` | 读取、创建或截断、追加、仅新建。`w` 在打开成功时就清空已有文件 |
| `b`、`+` | 前者选择二进制模式读写 bytes，后者增加读写能力，例如 `r+` 不截断 |
| `read()`、`readline()`、`readlines()` | 全部、单行、所有行列表。大文件优先 `for line in f`。文本模式 EOF 返回空字符串，空白行可能是 `"\n"` |
| `tell()`、`seek()` | 文本模式位置可作为恢复位置的标记，不宜直接当字符下标运算。按字节定位用二进制模式 |

### 10.2　游标与读写方法

| 语法 | 操作与返回值 |
|---|---|
| `f.read(n)` | 从当前位置最多读取 n 个字符或字节，并向后移动 |
| `f.readline()` | 读到下一处换行或文件末尾，通常保留换行符 |
| `f.write(data)` | 写入数据并返回写入的字符数或字节数，不自动换行 |
| `f.writelines(lines)` | 依次写入各项，不自动插入分隔符，返回 None |
| `f.seek(0)`、`f.tell()` | 回到文件开头、查询当前位置 |
| `f.close()` | 关闭流并释放资源，关闭后不能继续读写 |

```python
from io import StringIO

with StringIO() as f:
    assert f.write("甲\n乙") == 3
    assert f.read() == ""          # 写完时游标在末尾
    f.seek(0)
    assert f.readline() == "甲\n"
    assert f.read() == "乙"
    assert f.read() == ""
assert f.closed
```

### 10.3　上下文管理器与资源释放

**上下文管理器**把进入和离开代码块时要做的事情封装在一个对象里。`with 表达式 as 名字:` 先计算表达式获取管理器，再执行进入操作，随后运行缩进块。

`with` 类似 try-with-resources。进入时调用 `__enter__`，它的返回值绑定给 as 后的变量。成功进入后，即使代码块 return 或抛异常也会调用 `__exit__`。后者返回真值可以抑制异常，普通文件上下文会关闭文件并让异常继续传播。

### 10.4　综合案例 · 按列名流式计算平均分

**CSV** 用行表示记录、列表示字段。`csv.reader(f)` 逐条返回字段列表，`csv.DictReader(f)` 默认读取第一条记录作为列名，随后逐条返回字典。读取的普通字段默认是字符串，即使文件里写着 90，也要在计算前转换。`csv.writer(f).writerow(一行)` 写一条记录，`writerows(多行)` 批量写入。

原版用 `i[2]` 取第三列，再把所有分数放入列表。现在约定按“成绩”列读取，允许 0 分，拒绝非整数和越界值，空数据返回 None。拆成两层，解析函数只依赖文本流，文件路径和编码交给调用方。这样还能直接拿内存字符串做测试。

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

assert average(StringIO("成绩\n")) is None
assert average(StringIO("成绩\n0\n")) == 0
for bad in ("缺考", "101", "-1"):
    try:
        average(StringIO(f"姓名,成绩\n小林,{bad}\n"))
    except ValueError as exc:
        assert "第 2 行" in str(exc)
    else:
        raise AssertionError(bad)

with TemporaryDirectory() as folder:
    path = Path(folder) / "data.csv"
    with path.open("w", encoding="utf-8-sig", newline="") as f:
        csv.writer(f).writerows([["姓名", "成绩"], ["林,甲", 90], ["乙", 70]])
    with path.open("r", encoding="utf-8-sig", newline="") as f:
        assert average(f) == 80
```

- `newline=""` 把换行处理交给 csv 模块。姓名里的逗号由读写器处理，手动 `split(",")` 会把它拆错。`utf-8-sig` 读取时兼容有无 UTF-8 BOM 的文件。
- `reader.line_num` 记录读过的物理行数，含换行的引号字段会跨行。这里报出当前记录的结束行。示例遇到第一条错误即停止。
- 和 8.3 用相同的两个累加量。这里仅在文件读完后需要结果，局部变量已经够用。若每来一个分数就要把当前平均值返回给调用者，再选择闭包。
- 跨语言传输结构化数据可用 `json.dump/load`。`pickle` 能保存更多 Python 对象，反序列化可能执行代码，只加载可信来源的数据。

### 10.5　JSON 与逐行读取

`json.dump/load` 面向文件对象，`json.dumps/loads` 在 Python 对象与 JSON 字符串之间转换。单个 JSON 文档用 `json.load(f)`。若每行都是独立的 JSON 对象（JSON Lines），应逐行解析。

```python
import json
from io import StringIO

stream = StringIO()
for score in (0, 90):
    stream.write(json.dumps({"score": score}) + "\n")
stream.seek(0)
assert [json.loads(line)["score"] for line in stream] == [0, 90]
```

每条记录单独占一行，便于追加。JSON 编码器会转义字符串内部的换行符。

### 10.6　分块复制二进制文件与随机定位

旧课以音频文件演示复制。二进制模式不会进行字符解码和换行转换，适用于图片、音频、压缩包等。下面用包含非 UTF-8 字节的数据验证复制前后一致。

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
        assert f.tell() == 3 and f.read() == b"bc"
```

`read(n)` 在文件末尾返回 `b""`。`xb` 在目标存在时抛 FileExistsError，避免意外覆盖。`seek(offset, whence)` 的第二个参数取 0、1、2 时分别从开头、当前位置、末尾算起。文本模式不支持任意非零相对偏移，不能照搬上例。只需要普通文件复制时可用 `shutil.copyfile`，注意它可能覆盖现有目标。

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
| 拼接后根目录消失 | `root / child` 遇到绝对子路径时可能丢弃前面的路径。若约定输入是相对路径，先检查 `child.is_absolute()`，另行处理 `..` |
| 读完 JSON 后数字键查不到 | JSON 对象的键是字符串。`{1: "甲"}` 序列化再读回会得到 `{"1": "甲"}`，应统一键的类型 |

**流式读取技巧**　让生成器在 with 内逐条 yield。每次取值时文件仍处于打开状态。下面用内存流验证提前停止时也能关闭资源。

```python
from contextlib import closing
from io import StringIO

def nonblank(stream):
    with stream:
        for line in stream:
            if text := line.strip():
                yield text

source = StringIO("\n甲\n乙\n")
with closing(nonblank(source)) as rows:
    assert next(rows) == "甲"
    assert not source.closed
assert source.closed
```

这里约定生成器开始迭代后接管流的关闭。若文件由调用方管理，更简单的方式是在外层 `with open(...) as f:` 内完成遍历，处理函数只负责转换每一行。

## 11　面向对象 ｜ 从数据类到行为协议

**类**定义一组对象共有的行为，**实例**是调用类得到的具体对象。**属性**是通过点号访问的名字，**方法**是绑定到实例或类的可调用行为。用成绩记录举例，Grade 表示类，小林的成绩是一个实例，score 保存分数，describe 生成展示文本。

### 11.1　实例、类属性与三种方法

**基本语法**

```text
class 类名(父类):
    类属性 = 初始值

    def __init__(self, 参数):
        self.实例属性 = 参数

    def 方法名(self):
        return self.实例属性

对象 = 类名(实参)
结果 = 对象.方法名()
```

不需要指定父类时可写 `class 类名:`。调用类时无需 Java 的 new。实例调用方法时，Python 自动传入接收者，所以定义时写 self，调用时省略。

`__new__` 负责创建实例，`__init__` 初始化已有实例，后者必须返回 None。`obj.method(x)` 在普通实例方法下相当于 `Class.method(obj, x)`，显式的 self 对应 Java 的 this。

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

普通实例常有 `__dict__`，可以动态加属性。`slots=True` 在此例中限制实例属性并省去实例字典。`frozen=True` 只提供浅层约束，字段指向的列表仍可能被修改。`ClassVar` 让 dataclass 把及格线排除在实例字段之外。

### 11.2　类属性的共享与封装

**封装**把状态和校验规则放在一起。`@property` 允许调用方按属性名读取计算结果。只定义 getter 时，给该属性赋值会抛 AttributeError。需要受控写入时，见 11.3 的年龄校验。

普通类上写 `records = []` 会让多个实例共享同一列表。通过实例调用 `self.records.append(x)` 修改共享列表，而一般情况下 `self.records = []` 会创建同名实例属性，遮住类属性。每个实例独有的数据应在 `__init__` 中创建，或使用默认工厂。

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

    def label(self):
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

子类用 `class Child(Parent):` 声明。子类自己定义初始化逻辑时，若需要父类初始化，应显式调用 `super().__init__(...)`。多继承下 `super()` 沿方法解析顺序继续查找，可用 `Child.__mro__` 查看顺序。

下面的两个类没有共同的业务父类。`Protocol` 让 IDE 可以检查它们是否提供 `speak()`，类无需显式声明 implements。

```python
from typing import Protocol

class Speaker(Protocol):
    def speak(self) -> str: ...

class Dog:
    def speak(self) -> str:
        return "汪"

class Alien:
    def speak(self) -> str:
        return "你好，地球"

def greet(obj: Speaker) -> str:
    return obj.speak()

assert [greet(x) for x in (Dog(), Alien())] == ["汪", "你好，地球"]
```

只要求某种行为时可用结构化类型 Protocol。若要共享实现并在实例化时强制子类实现抽象方法，可用 `abc.ABC` 和 `@abstractmethod`。普通方法里单写 `raise NotImplementedError` 只会在调用到该方法时失败。

### 11.4　魔法方法速查

**魔法方法**是 Python 为语言操作约定的特殊方法，名称两侧各有两个下划线。类实现这些方法后，调用方就能通过内置函数、运算符或语句使用对象。例如第 11.2 节的 GradeBook 实现了 `__iter__`，所以 `sum(a)` 可以逐个取得分数。日常调用优先写 `len(a)`，把具体细节留给类实现。

| 使用方写法 | 对象提供的协议 |
|---|---|
| `repr(x)`、`str(x)` | `__repr__` 面向调试，`__str__` 面向展示 |
| `x == y`、`hash(x)` | `__eq__`、`__hash__`，参与值比较与哈希容器 |
| `len(x)`、`for item in x`、`x[k]` | `__len__`、`__iter__`、`__getitem__`。未实现 `__bool__` 时，长度为零的对象判假 |
| `x(...)` | `__call__`，有状态对象也可以作为可调用对象使用 |
| `with x as resource` | `__enter__`、`__exit__`，对应第 10 节的资源生命周期 |

### 11.5　可调用对象与策略模式

Java 中常把不同算法抽象成策略接口。Python 可以直接传函数，也可以让对象实现 `__call__`，将配置保存在实例上。下面两种策略都符合 `Callable[[int], int]`，即接收一个整数并返回一个整数。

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

**引用**决定对象能否继续被访问。重新赋值、`del`、函数返回都可能减少引用，其他名字、容器或闭包仍可能持有对象。CPython 通常通过引用计数回收对象，并由循环垃圾收集器处理部分引用环。Java 与 Python 都应把资源释放写在明确的生命周期中。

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

`str` 面向用户，repr 保留便于调试的类名和字段。其他常见配对包括减法 `__sub__`、乘法 `__mul__`、矩阵乘法 `__matmul__`、小于 `__lt__`。仅当运算对业务对象有明确含义时再实现。

**自定义真值**　执行 `if obj:` 时，优先调用 `__bool__`，其次尝试 `__len__`，两者都没有时对象通常为真。旧课让人员对象用年龄决定真值，容易让调用方混淆“有这个人”和“满足年龄条件”。此类业务规则更适合写成 `person.age >= 18` 或名为 `is_adult` 的属性。若只是按年龄排序，用 `sorted(people, key=lambda p: p.age)` 就能避免把某一种排序标准固定到类上。

### 11.8　对象设计 · 类型标注、值相等与可变状态

| 常见理解 | 实际行为与建议 |
|---|---|
| `isinstance(rows, list[int])` 能校验列表元素 | 带参数的泛型不能这样用于运行时检查。先检查 `isinstance(rows, list)`，再用 `all(type(x) is int for x in rows)`。要求非空时另加长度检查 |
| `@dataclass(frozen=True)` 会递归冻结数据 | 它限制字段重新赋值，字段指向的列表仍可修改。不可变记录优先使用元组和不可变成员 |
| 实现 `__eq__` 后对象自然能作为字典键 | 自定义值相等却未定义合适的哈希时，实例通常不可哈希。按稳定的业务 ID 建索引更直接 |
| `self.count += 1` 会修改普通整数类属性 | 从类上读取初始值后，会写入同名实例属性。按具体类统计用 `cls.count += 1`，多个子类共用一个计数时要明确写入哪个类 |

**调试属性来源**　对有实例字典的普通对象，可比较 `vars(obj)` 和 `vars(type(obj))`，定位实例上是否有同名属性。使用 slots 且没有 `__dict__` 的实例不支持 `vars(obj)`。

## 附录 A　常用模板 ｜ 复制后可独立运行

每个代码块都带齐导入和用例。复制到项目时保留函数或类，把示例输入换成实际参数。A.1 可以保存为脚本，A.6 可以保存为测试文件。文件读写示例只在临时目录中创建测试数据。

| 想完成的任务 | 模板入口 | 可以替换的部分 |
|---|---|---|
| 写带参数的命令行脚本 | A.1 · `main` | 参数类型、业务逻辑和退出码 |
| 统一记录函数耗时和失败信息 | A.2 · `timed` | 日志级别和输出格式 |
| 加载 JSON 配置并校验 | A.3 · `load_config` | 必填字段、默认值和取值范围 |
| 把流式输入切成小批 | A.4 · `batches` | 批大小和每批处理逻辑 |
| 遍历目录并筛选文件 | A.5 · `find_files` | 根目录、匹配模式和排除规则 |
| 编写回归测试 | A.6 · `ScoreTests` | 被测函数、样例表和预期异常 |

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

`parse_args(None)` 从命令行读取参数，测试时可直接调用 `main(["60", "90", "--limit", "80"])`。正常退出码为 0，本例业务校验失败返回 1，argparse 遇到无法转换的参数时默认退出码为 2。仅在脚本入口退出进程，便于其他模块导入函数。

### A.2　日志与同步函数计时装饰器

`logging.getLogger(__name__)` 按模块命名日志记录器。`perf_counter` 用于测量时间间隔。`logger.exception` 在异常处理块里记录堆栈，再用 raise 让调用方决定如何恢复。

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

实际使用写 `for chunk in batches(source, 500):`，每轮处理完即释放对该批的引用。示例的 `list(...)` 仅用于核对结果。生成器里的参数校验在首次迭代时发生。若把 `iter(source)` 移到循环内部，对列表会反复拿到第一批。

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

### A.6　标准库单元测试与异常断言

保存为 `test_score.py`，在所在目录运行 `python -m unittest -v test_score`。`TestCase` 类似 JUnit 测试类，`subTest` 让一组输入分别报告失败，`assertRaises` 检查预期异常。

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

将业务函数移入模块后，测试文件可以改用 `from scores import parse_score`，前提是已在 scores.py 中定义该函数。`unittest` 的断言方法在优化模式下也能工作。

## 复习自测 ｜ 能预测运行结果，再看答案

1. 字典中有 `{"score": 0}`，怎样区分零分、缺键、显式 None？
2. 把 `make_averager()` 放进每次处理单条数据的函数里，为什么均值总等于当前值？
3. 装饰器能正常打印日志，但方法结果变成 None，优先查哪里？
4. 同一批数据先求和再计数，第二次遍历得到零，可能是什么原因？
5. 为何直接运行模块成功，导入时也意外开始读取文件？

<details>
<summary>展开参考答案</summary>

1. 先判断 `"score" in d`，存在时再用 `d["score"] is None`。若只想查一次，用 `missing = object()` 和 `d.get("score", missing)`，按身份判断。
2. 每次都创建了新闭包。将工厂调用移到批次开始处，每个批次复用自己的函数。
3. 检查 wrapper 是否写了 `return fn(*args, **kwargs)`，以及 finally 中是否有覆盖结果的 return。
4. 输入可能是迭代器，第一次已经耗尽。像 CSV 案例那样在同一个循环内累计总和与数量。
5. 导入会执行顶层语句。把读取动作放进入口函数，在 `__name__` 判断下调用，同时检查装饰器工厂和默认参数是否有副作用。

</details>
