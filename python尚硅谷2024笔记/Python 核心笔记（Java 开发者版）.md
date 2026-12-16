# 从 Java 到 Python ｜ 尚硅谷 2024 第 1～11 章精编

适合已有 Java 项目经验、想快速读写 Python 的开发者。示例使用 Python 3.10+ 和标准库。每个 Python 代码块都能单独运行，`assert` 给出预期结果，断言通过时本身没有输出。部分案例会打印日志或测试报告。实际业务校验用 `raise`，因为优化模式可以移除断言。

**阅读路线**　第一次读，建议先看第 2 节的对象绑定、第 6 节的容器和第 8 节的函数，再用第 10 节的 CSV 案例串起来。章节编号与原笔记一致，保留课堂题目，压缩安装截图、术语表和重复语法练习。

| 从 Java 带来的问题 | Python 中先看什么 | 位置 |
|---|---|---|
| 运行时用的是哪套依赖？ | 解释器、虚拟环境、模块缓存 | 1、9 |
| 为什么改了另一个变量？ | 名称绑定、浅拷贝、可变默认值 | 2、6、8.1 |
| 为什么 0 变成了默认值？ | 真值、短路返回值、缺失键 | 3、6 |
| Stream 遍历完还能用吗？ | 可迭代对象、迭代器、生成器 | 5、6 |
| 如何保存状态、给函数统一加日志？ | 闭包、装饰器、包装顺序 | 8.2～8.6 |
| 如何处理坏数据和资源释放？ | 异常链、上下文管理器 | 7、10 |
| DTO、接口、工厂方法怎么写？ | dataclass、Protocol、classmethod | 11 |
| 想练习嵌套循环、二分查找、哈希表和栈？ | 九九乘法表、首个达标位置、两数之和、括号匹配 | 5.5～5.6、6.7～6.8 |
| 如何排查数据错误、验证边界？ | 断点、异常链、表驱动测试 | 7.4、附录 A.6 |
| 如何写一个可重复使用的脚本？ | 参数与退出码、日志计时、配置、批处理、文件扫描 | 附录 A.1～A.5 |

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

### 2.3　案例 · 超市买苹果，返 5 元

原题单价 10.5，重量 7.5。类比 Java 的 BigDecimal，用十进制字符串构造金额。这里约定在结算时按分舍入，恰好一半时向远离零的方向舍入。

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

```python
s = "中文"
data = s.encode("utf-8")
assert len(s) == 2 and len(data) == 6
assert data.decode("utf-8") == s
assert s.replace("文", "国") == "中国" and s == "中文"
```

### 2.5　案例 · 拆分键值对并提取字段

```python
line = "  name=小林,Python,Java  "
key, sep, value = line.strip().partition("=")
assert sep and key == "name"
name, *skills = value.split(",")
assert "/".join(skills) == "Python/Java"
assert skills[0][:2] == "Py" and name[::-1] == "林小"
assert "report.csv".removesuffix(".csv") == "report"
```

切片 `s[start:stop:step]` 左闭右开，`s[-1]` 取末项。索引越界抛异常，切片会截到可用范围。`split()` 合并连续空白，`split(",")` 保留相邻逗号间的空字段。`strip("ab")` 从两端移除属于字符集合的字符，精确删除前缀用 `removeprefix`。查找失败时 `find` 返回 -1，`index` 抛 `ValueError`，仅判断存在用 `in`。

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

### 4.3　组合条件与短路

**案例 · 闰年与年内序号**。能被 100 整除的年份需要再检查 400。日期运算交给标准库，避免手写月份表时漏掉闰日。

```python
from datetime import date

def is_leap(year):
    return year % 400 == 0 or (year % 4 == 0 and year % 100 != 0)

assert not is_leap(1900) and is_leap(2000) and is_leap(2024)
d = date.fromisoformat("2024-02-25")
assert (d - date(d.year, 1, 1)).days + 1 == 56
```

### 4.4　结构化模式匹配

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

### 5.3　案例 · 用循环判断质数

若 n 有非平凡因数，至少一个不超过 √n。`isqrt` 精确取整数平方根，右端加 1 才能检测 49 的因数 7。

```python
from math import isqrt

def is_prime(n):
    if n < 2:
        return False
    for divisor in range(2, isqrt(n) + 1):
        if n % divisor == 0:
            break
    else:
        return True
    return False

assert [n for n in range(12) if is_prime(n)] == [2, 3, 5, 7, 11]
assert not is_prime(49)
```

### 5.4　可迭代对象、迭代器与生成器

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

### 5.5　经典案例 · 九九乘法表与嵌套循环

**嵌套循环**让外层每前进一步，内层都重新遍历一次。生成下三角乘法表时，外层决定第几行，内层的上限由当前行号决定。

```python
def multiplication_table(n=9):
    rows = []
    for i in range(1, n + 1):
        cells = []
        for j in range(1, i + 1):
            cells.append(f"{j}×{i}={i * j}")
        rows.append("  ".join(cells))
    return rows

rows = multiplication_table()
assert rows[2] == "1×3=3  2×3=6  3×3=9"
assert len(rows) == 9 and rows[-1].endswith("9×9=81")
assert multiplication_table(0) == []
```

要显示整张表，用 `print(*rows, sep="\n")`。把 cells 放到外层循环之前会使上一行的内容累积到下一行。这里共计算 `1 + 2 + … + 9 = 45` 个乘积。内层的 break 只退出当前行的循环。

### 5.6　经典案例 · 二分查找第一个不小于目标值的位置

给定升序分数，找第一个达到及格线的下标。Java 的 `Arrays.binarySearch` 命中重复值时不保证返回最左位置。这里明确约定返回左边界，全部未达标时返回序列长度。

```python
from bisect import bisect_left

def lower_bound(scores, target):
    lo, hi = 0, len(scores)
    while lo < hi:
        mid = (lo + hi) // 2
        if scores[mid] < target:
            lo = mid + 1
        else:
            hi = mid
    return lo

for scores in ([], [30, 50], [60, 60], [40, 60, 60, 90]):
    assert lower_bound(scores, 60) == bisect_left(scores, 60)
assert lower_bound([40, 60, 60, 90], 60) == 1
```

每轮保持 lo 左边的数都小于目标，hi 及其右边的数都大于或等于目标。相等时保留 mid 作为可能的答案，继续向左缩小范围。列表查找耗时 O(log n)，实际项目直接调用 `bisect_left`。要确认目标确实存在，还需检查 `i < len(scores) and scores[i] == target`。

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

### 6.7　经典案例 · 两数之和与字典索引

从整数列表中找两个不同位置，使其和等于 target。返回一对下标，无解时返回 None。Java 中常用 HashMap 保存已遍历的值和位置，Python 用 dict 即可。

```python
def two_sum(nums: list[int], target: int) -> tuple[int, int] | None:
    seen = {}
    for i, value in enumerate(nums):
        need = target - value
        if need in seen:
            return seen[need], i
        seen.setdefault(value, i)
    return None

assert two_sum([2, 7, 11, 15], 9) == (0, 1)
assert two_sum([3, 3], 6) == (0, 1)
assert two_sum([3], 6) is None
assert two_sum([], 6) is None
```

先查再存，保证不会把当前元素用两次。`if seen.get(need):` 会漏掉下标 0。`setdefault` 保留相同值第一次出现的位置。平均耗时 O(n)，额外空间 O(n)。

### 6.8　经典案例 · 用栈检查括号匹配

栈遵循后进先出。列表尾部的 `append` 和 `pop` 对应 Java Deque 的压栈和出栈。这里忽略普通字符，只检查三类括号，不解析字符串字面量或转义符。

```python
def balanced(text):
    pairs = {")": "(", "]": "[", "}": "{"}
    stack = []
    for ch in text:
        if ch in "([{":
            stack.append(ch)
        elif ch in pairs:
            if not stack or stack.pop() != pairs[ch]:
                return False
    return not stack

assert balanced("f(a[0], {b})") and balanced("")
assert not balanced("([)]")       # 数量相同但顺序错
assert not balanced(")")          # 多出右括号
assert not balanced("((")         # 留下左括号
```

`not stack` 为真时 or 短路，避免从空列表弹出元素。若只统计左右括号总数，就无法识别交叉嵌套。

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

### 7.3　自定义异常与异常链

**案例 · 计算器的除法分支**。在文本转换边界补充错误上下文，让调用方仍能查到原始异常。

```python
class CalculationError(Exception):
    pass

def divide(left: str, right: str) -> float:
    try:
        a, b = float(left), float(right)
    except ValueError as exc:
        raise CalculationError("操作数必须是数字") from exc
    else:
        if b == 0:
            raise CalculationError("除数不能为零")
        return a / b

assert divide("9", "2") == 4.5
try:
    divide("x", "2")
except CalculationError as exc:
    assert isinstance(exc.__cause__, ValueError)
else:
    raise AssertionError("非法输入应抛出异常")
```

- `else` 仅在 try 正常走到末尾时执行，里面抛出的异常不会被同组 except 捕获。缩小 try 范围能避免误吞后续逻辑的错误。
- `except` 中单写 `raise` 原样重抛。`raise ... from exc` 建立异常链。看 traceback 先读末行，再沿调用栈定位自己的代码，有异常链时回看原始原因。
- `finally` 适合清理，避免在其中 return 覆盖原结果或压掉异常。文件等资源优先用 `with`。避免裸 `except:`，它连用户中断也会捕获。

### 7.4　调试案例 · 找出批量导入中的第一条坏数据

**断点**让程序在指定位置暂停，便于查看当前变量和调用栈。先给错误补上数据来源，再用同一条输入复现。下面保留输入顺序，错误行号从 1 开始。

```python
def parse_scores(lines):
    result = []
    for line_no, raw in enumerate(lines, start=1):
        try:
            result.append(int(raw.strip()))
        except ValueError as exc:
            raise ValueError(f"第 {line_no} 行无法转成整数，原值为 {raw!r}") from exc
    return result

assert parse_scores(["0", " 90 "]) == [0, 90]
try:
    parse_scores(["90", "  ", "75"])
except ValueError as exc:
    assert "第 2 行" in str(exc) and isinstance(exc.__cause__, ValueError)
else:
    raise AssertionError("空白行应报错")
```

1. 在 PyCharm 给 `result.append(...)` 所在行设置条件断点 `line_no == 2`。使用终端时，可在 try 前临时加入 `if line_no == 2: breakpoint()`。
2. 查看 `repr(raw)`、`raw.strip()` 和 `result`，此时分别为 `'  '`、`''` 和 `[90]`。调试器中单步越过该行就会进入异常分支。
3. 与调用方约定空白行应跳过还是报错，再把选择写成测试。真实导入若含敏感字段，错误信息只记录行号和字段名。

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

### 10.5　课堂案例 · 追加日记与按日期查询

每条日记独占一个物理行，行内存储一个 JSON 对象，这种格式常称 JSON Lines。与直接拼接文本相比，正文中的引号和换行可以由 JSON 编码器处理。路径与日期由调用方传入，便于测试。

```python
import json
from datetime import date
from pathlib import Path
from tempfile import TemporaryDirectory

def append_entry(path: Path, day: date, text: str):
    record = {"day": day.isoformat(), "text": text}
    with path.open("a", encoding="utf-8") as f:
        f.write(json.dumps(record, ensure_ascii=False) + "\n")

def entries_on(path: Path, day: date):
    with path.open(encoding="utf-8") as f:
        for line in f:
            record = json.loads(line)
            if record["day"] == day.isoformat():
                yield record["text"]

with TemporaryDirectory() as folder:
    path = Path(folder) / "diary.jsonl"
    today = date(2024, 2, 29)
    append_entry(path, today, "上午读书\n下午写代码")
    append_entry(path, today, "复习装饰器")
    assert list(entries_on(path, today)) == ["上午读书\n下午写代码", "复习装饰器"]
    assert list(entries_on(path, date(2024, 3, 1))) == []
```

`dumps/loads` 在 Python 对象和 JSON 文本之间转换，`dump/load` 直接读写文件对象。整份 JSON 数组可用 `json.load(f)`，多行独立记录则要逐行解析。例子按单进程顺序追加设计，查询文件不存在时会抛 FileNotFoundError。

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

**封装**将状态和维护状态规则的操作组织在一起。对外暴露稳定的属性名或方法，内部负责校验。下面把余额作为只读属性，金额单位为分。公开的存款方法负责校验金额。

```python
class Account:
    def __init__(self):
        self._balance = 0

    @property
    def balance(self):
        return self._balance

    def deposit(self, cents: int):
        if type(cents) is not int or cents <= 0:
            raise ValueError("存款必须是正整数分")
        self._balance += cents

a, b = Account(), Account()
a.deposit(500)
assert a.balance == 500 and b.balance == 0
assert isinstance(Account.balance, property)
```

读取 `a.balance` 会自动执行 getter。由于没定义 setter，直接写 `a.balance = 1` 会抛 AttributeError。若业务允许直接赋值，可用 `@balance.setter` 装饰同名方法，在方法体中校验后写入 `self._balance`。写回 `self.balance` 会再次触发 setter，导致递归。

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

`_balance` 表示内部使用的约定。`__balance` 会触发名称改写，主要减少继承中的命名冲突，仍可被访问。账户余额需要约束时，可用只读 property 展示余额，把修改集中到校验过的存取款方法。

### 11.3　继承、多态与鸭子类型

**继承**让子类复用父类实现。**重写**是在子类中提供同名方法来改变行为。**多态**让同一调用表达式根据实际对象执行不同实现。**鸭子类型**关注对象能否完成所需操作，允许无共同业务父类的对象参与同一调用。

```python
class Animal:
    def __init__(self, name):
        self.name = name

    def speak(self):
        return self.name

class Dog(Animal):
    def speak(self):
        return super().speak() + "：汪"

pet = Dog("豆豆")
assert isinstance(pet, Animal)
assert pet.speak() == "豆豆：汪"
```

`Dog("豆豆")` 使用继承的初始化方法。`pet.speak()` 先找到 Dog 的实现，再由 `super().speak()` 调用解析顺序中的下一份实现，最后拼接文本。

子类用 `class Child(Parent):` 声明。子类自己定义初始化逻辑时，若需要父类初始化，应显式调用 `super().__init__(...)`。多继承下 `super()` 沿方法解析顺序继续查找，可用 `Child.__mro__` 查看顺序。

原课用不同对象的 `speak()` 演示多态。加上 `Protocol` 后，IDE 也可以检查调用约定，类无需显式声明 implements。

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

### 11.5　经典案例 · 用策略模式替换不断增长的条件分支

同一个结算流程需要支持原价、满减和打折。Java 中通常把不同算法抽象为策略接口。Python 中若策略只有一个操作，可以直接传函数。**可调用对象**还可以通过 `__call__` 携带配置，像函数一样使用。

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
    if type(cents) is not int or cents < 0:
        raise ValueError("原价必须是非负整数分")
    due = policy(cents)
    if type(due) is not int or not 0 <= due <= cents:
        raise ValueError("优惠后的金额无效")
    return due

discount = FullReduction(10000, 2000)
assert checkout(9999, discount) == 9999
assert checkout(10000, discount) == 8000
assert checkout(10000, lambda x: x * 9 // 10) == 9000
assert checkout(0, lambda x: x) == 0
```

`Callable[[int], int]` 描述接收一个整数并返回整数的调用约定。这里按分计算，九折后不足一分的部分向下取整。一次性规则可以用函数，需携带阈值且希望能查看配置时可用上面的数据类。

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
