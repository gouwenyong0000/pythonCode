> 本文由 [简悦 SimpRead](http://ksria.com/simpread/) 转码， 原文地址 [blog.csdn.net](https://blog.csdn.net/weixin_57355007/article/details/127045095)

**目录**

[一 单变量求解](#%E4%B8%80%C2%A0%E5%8D%95%E5%8F%98%E9%87%8F%E6%B1%82%E8%A7%A3%C2%A0) 

[二 模拟运算表](#t0)

[1 多变量的模拟测算（行＆列）](#t1)

[2  单变量的模拟测算（行 / 列）](#t2)

一 [单变量求解](https://so.csdn.net/so/search?q=%E5%8D%95%E5%8F%98%E9%87%8F%E6%B1%82%E8%A7%A3&spm=1001.2101.3001.7020) 
-----------------------------------------------------------------------------------------------------------------

*   选中整个表格 → 数据 - 模拟分析 - 单变量求解  → 输入以下变量
*   目标单元格：运算结果 Y 所在的单元格（即公式所在的位置，E2 单元格内容为'=exp（A2）/SIN（B2）+TAN（C2）*d2'）；
*   目标值：运算结果 Y 的预设值（此处即假设 Y 求得为 10，X1/X2/X3 的值皆为 1，需求出单一变量 Y4 即 D2 单元格的值为多少）；
*   可变单元格：代求的单一变量的单元格位置（此处即 X4 的位置）

![](https://i-blog.csdnimg.cn/blog_migrate/e0b28e133be40b2875180286959915a0.jpeg)

*    运算结果如下：
        
    ![](https://i-blog.csdnimg.cn/blog_migrate/6e6feb60aeb978b13975e3f54f36f2b4.jpeg)
    

 即预设 Y=10，X1=1，X2=1，X3=1，求得单一变量 X4 = 4.346715

二 [模拟运算表](https://so.csdn.net/so/search?q=%E6%A8%A1%E6%8B%9F%E8%BF%90%E7%AE%97%E8%A1%A8&spm=1001.2101.3001.7020)
----------------------------------------------------------------------------------------------------------------

### 1 [多变量的模拟测算](https://so.csdn.net/so/search?q=%E5%A4%9A%E5%8F%98%E9%87%8F%E7%9A%84%E6%A8%A1%E6%8B%9F%E6%B5%8B%E7%AE%97&spm=1001.2101.3001.7020)（行＆列）

*   在表格范围内的首行首列输入待测算的公式 → 选中整个数据表 → 数据 - 模拟分析 - 模拟运算表。
*   如下图为预期回报测算，已在 D8 输入模拟公式，公式所引用的参数为左上角 B 列数值
*   ![](https://i-blog.csdnimg.cn/blog_migrate/b48e429fc8755a53eb79dcdf46cfc920.jpeg)

 输入参数（变量 x / 变量 y / 结果值 z 的关系）后点【确定】

*   输入引用行的单元格：即公式中要替换的变量 X 所在的位置（此处为原公式中引用的单元格 B3，即投资年利润率）
*   输入引用列的单元格：即公式中要替换的变量 Y 所在的位置（此处为原公式中引用的单元格 B2，即投资年数）
*   ![](https://i-blog.csdnimg.cn/blog_migrate/d9d77fbdf7b21e7184f8a73fe804d7fd.jpeg)
*    输出结果如下，点（确定）后所有空白单元格已测算完成

![](https://i-blog.csdnimg.cn/blog_migrate/609d4803cf889d9704241ea42e732906.jpeg)

### 2  单变量的模拟测算（行 / 列）

*   如要测算单变量 X 或单变量 Y，另一个变量不变的情况下
*   则同样在第一个参数后的首行 / 首列输入公式
*   模拟运算表就只需要输入引用的行 / 列的单元格，另一个位置留空。
*   如下图，仅测算变量 Y 投资年数：![](https://i-blog.csdnimg.cn/blog_migrate/5d8bcb7e9db2f367797ee8927115838d.jpeg)



> 本文由 [简悦 SimpRead](http://ksria.com/simpread/) 转码， 原文地址 [zhuanlan.zhihu.com](https://zhuanlan.zhihu.com/p/641504547)

[模拟分析](https://zhida.zhihu.com/search?content_id=230687828&content_type=Article&match_order=1&q=%E6%A8%A1%E6%8B%9F%E5%88%86%E6%9E%90&zd_token=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJ6aGlkYV9zZXJ2ZXIiLCJleHAiOjE3NTc3ODAzMzIsInEiOiLmqKHmi5_liIbmnpAiLCJ6aGlkYV9zb3VyY2UiOiJlbnRpdHkiLCJjb250ZW50X2lkIjoyMzA2ODc4MjgsImNvbnRlbnRfdHlwZSI6IkFydGljbGUiLCJtYXRjaF9vcmRlciI6MSwiemRfdG9rZW4iOm51bGx9.vXguR8E1zTj_J971FDyzexb3Q-bGPULuxqAoGzNgq-M&zhida_source=entity)
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

Excel 中最为人称赞的功能之一是可以创建动态模型。由我们前面已经掌握的知识，可以很简单创建一个随引用单元格变化而变化的公式，但如果参数较多、公式较为复杂时，管理起来比较混乱。

Excel 为解决这种场景，有一个非常实用的工具，叫 “模拟分析”。

举个例子，假设我希望**通过投资理财实现 10 年后资产超过 500 万**，那么我需要多少本金和年化收益率，目标有可能能达成。影响 10 年后资产的关键因素有 2 个，一是初始本金，二是年化收益率。

第一步，我们需要建立 10 年后资产与初始本金及年化收益率的公式关系。

![](https://pic4.zhimg.com/v2-0db1c8646bec14740ae9cad79304527f_1440w.jpg)

第二步，建立[模拟运算表](https://zhida.zhihu.com/search?content_id=230687828&content_type=Article&match_order=1&q=%E6%A8%A1%E6%8B%9F%E8%BF%90%E7%AE%97%E8%A1%A8&zd_token=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJ6aGlkYV9zZXJ2ZXIiLCJleHAiOjE3NTc3ODAzMzIsInEiOiLmqKHmi5_ov5DnrpfooagiLCJ6aGlkYV9zb3VyY2UiOiJlbnRpdHkiLCJjb250ZW50X2lkIjoyMzA2ODc4MjgsImNvbnRlbnRfdHlwZSI6IkFydGljbGUiLCJtYXRjaF9vcmRlciI6MSwiemRfdG9rZW4iOm51bGx9.ITyc4xlX_An9v7W6rQJl33Xk3e3hL6PSla3J0NUAn7s&zhida_source=entity)的初始表格，左上角是链接到目标单元格的公式。

![](https://pic2.zhimg.com/v2-3cb0d1d83b6d0e3bb4034431136f7351_r.jpg)

第三步，选中初始表格，运用 “数据”|“预测”|“模拟分析”|“模拟运算表” 来输出模拟运算结果。

![](https://pic3.zhimg.com/v2-adcfa0f1d2cbf2fd024643f9c2117ea0_b.jpg)

用条件格式将结果超过 500 万的标识出来，可以看到，有三种可能的组合。

*   初始资产 50 万，年化收益率在 25%-30% 之间。
*   初始资产 100 万，年化收益率在 15-20% 之间。
*   初始资产 200 万，年化收益率在 10% 偏下一点。

![](https://pic4.zhimg.com/v2-fbdca5c959309673e180284c9be6ebc5_r.jpg)

模拟分析一般是用来解决 what-if 问题，还可以通过多种组合的模拟数据，判断结果受哪个因素影响更大，即敏感度分析。

在上面这个例子中，10 年后的资产受年化收益率的影响更大一些，因为同样目标是 500 万，但初始资产 50 万是 200 万的 1/4，但年化收益率却不需要是 10% 的 4 倍，25-30% 即可。

这就是**复利的力量**。——爱因斯坦所说的第 8 大奇迹。

这只是双因素模拟分析。如果因素再加一个呢，比如再加上每年的工资结余。

这就得用上[方案管理器](https://zhida.zhihu.com/search?content_id=230687828&content_type=Article&match_order=1&q=%E6%96%B9%E6%A1%88%E7%AE%A1%E7%90%86%E5%99%A8&zd_token=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJ6aGlkYV9zZXJ2ZXIiLCJleHAiOjE3NTc3ODAzMzIsInEiOiLmlrnmoYjnrqHnkIblmagiLCJ6aGlkYV9zb3VyY2UiOiJlbnRpdHkiLCJjb250ZW50X2lkIjoyMzA2ODc4MjgsImNvbnRlbnRfdHlwZSI6IkFydGljbGUiLCJtYXRjaF9vcmRlciI6MSwiemRfdG9rZW4iOm51bGx9.SNEg30AlwYQ0HiTmewI1WcspqIQfHK-TIQ0q1PJiu7A&zhida_source=entity)了。

第一步，仍然是先公式建模。

![](https://pica.zhimg.com/v2-10a3770108c96c554e2a26fad22bffec_r.jpg)

第二步，添加方案，设置每个方案的参数值。操作路径是 “数据”|“预测”|“模拟分析”|“方案管理器”|“添加”。

![](https://pic4.zhimg.com/v2-f6aa01a3d35537809667ca0b84f1bdf5_r.jpg)![](https://pica.zhimg.com/v2-a124662ce43adebc3e5d5a809fefdccc_r.jpg)

第三步，将输入参数和输出结果，定义名称。“公式”|“定义的名称”|“工具所选内容创建”，选择最左列。

![](https://pica.zhimg.com/v2-ef6c74eb309f6623aa3bef088da840be_r.jpg)

在名称管理器，可以看到刚刚定义的名称。

![](https://picx.zhimg.com/v2-f106d933709c4d2e6f22cc2c23ae3b43_r.jpg)

第四步，输出方案。操作路径是 “数据”|“预测”|“模拟分析”|“方案管理器”|“摘要”。

![](https://pica.zhimg.com/v2-5a6414c5109e6b52c051378c8544523e_r.jpg)![](https://pic1.zhimg.com/v2-c9855cc85d1c5fd43f44b82c6824ad54_r.jpg)

但参数数量不多、公式不复杂，且方案数量也不多的时候，使用方案管理器的必要性不大。

手动模拟结果如下。除了公式冗余外，没有其他缺点。相比方案管理器，调整参数更加方便，公式可以追踪，这更有掌控感。

![](https://pic4.zhimg.com/v2-dfe28574dd6cd4d5b06cfa2226872c87_r.jpg)

[规划求解](https://zhida.zhihu.com/search?content_id=230687828&content_type=Article&match_order=1&q=%E8%A7%84%E5%88%92%E6%B1%82%E8%A7%A3&zd_token=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJ6aGlkYV9zZXJ2ZXIiLCJleHAiOjE3NTc3ODAzMzIsInEiOiLop4TliJLmsYLop6MiLCJ6aGlkYV9zb3VyY2UiOiJlbnRpdHkiLCJjb250ZW50X2lkIjoyMzA2ODc4MjgsImNvbnRlbnRfdHlwZSI6IkFydGljbGUiLCJtYXRjaF9vcmRlciI6MSwiemRfdG9rZW4iOm51bGx9.nQBZIIT3SJMrVMY7SmlG_lIfYGC355MgJ2YPe78u2fQ&zhida_source=entity)
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

规划求解要解决的问题跟上述问题相反。上述问题是，我们已经有了方案（参数），能达到什么目标。只不过方案可以有多个进行比较。

而规划求解是，假设我已经知道需要达到什么样的目标，在既定的限制条件下，我能做什么。

我们将上述案例变换一下，假设我有 50 万初始资产，需要多少年化收益率，可以 10 年后总资产达到 500 万。

第一步，建立 10 年后资产与初始本金及年化收益率的公式关系，明确固定条件和可变条件。

![](https://pica.zhimg.com/v2-e1c4bfd4ef44f07a429f08a7c527eeda_r.jpg)

第二步，点击 “数据”|“分析”|“规划求解”，选择“设置目标” 为十年后资产，可变单元格为年化收益率，点击求解，保留规划结果。

可知，50 万初始资产在 10 年后变成 500 万，需要年化收益率达到 26%。

![](https://picx.zhimg.com/v2-d56b39fb9a24be81d11ccd563f3277fd_b.jpg)

这其实是一个非常简单的规划求解案例，用代数求解法在 Excel 通过公式也可以得出。

规划求解的难点从来都不在解法上，而是在模型的构建上。

再讲一个稍微复杂的案例，是《[数据、模型与决策](https://zhida.zhihu.com/search?content_id=230687828&content_type=Article&match_order=1&q=%E6%95%B0%E6%8D%AE%E3%80%81%E6%A8%A1%E5%9E%8B%E4%B8%8E%E5%86%B3%E7%AD%96&zd_token=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJ6aGlkYV9zZXJ2ZXIiLCJleHAiOjE3NTc3ODAzMzIsInEiOiLmlbDmja7jgIHmqKHlnovkuI7lhrPnrZYiLCJ6aGlkYV9zb3VyY2UiOiJlbnRpdHkiLCJjb250ZW50X2lkIjoyMzA2ODc4MjgsImNvbnRlbnRfdHlwZSI6IkFydGljbGUiLCJtYXRjaF9vcmRlciI6MSwiemRfdG9rZW4iOm51bGx9.0wId96Ho4c_qsylMn6Ax5pC68U9Jruu0v6VFiUYBAGQ&zhida_source=entity)：基于电子表格的建模和案例研究方法》这本书的一个案例习题。

一家手机制造商的营销小组计划进行一次电话调研，以确定消费者对一款正在开发的手机的态度。为了使这一分析具有充足的样本量，他们需要接触至少 100 名年轻男性 ( 40 岁以下）、150 名年龄较大的男性（40 岁以上）、120 名年轻女性（40 岁以下）和 200 名年龄较大的女性 (40 岁以上）。白天打一个电话的成本是 1 美元，晚上打一个电话的成本是 1.5 美元（因为晚上人工成本较高）。不管有没有人接听电话，这一成本都会发生。下表给出了特定类型的消费者接听电话的概率。假设不管是谁先接听电话, 调研都可以开始进行。另外，由于晚上员工数量有限，所以最多只能有 1/3 的电话是在晚上打出的。营销小组应该如何做才能以最低的成本满足样本量的要求?

![](https://pic2.zhimg.com/v2-9d754e7c8b3a2c2c0c1e21288baf03c1_r.jpg)

先构建模型。

假设条件是白天和晚上各打多少个电话（绿色底纹），初始数值随便先写一个，分别是 1 和 0。目标总成本 = C34*C35+D34*D35。

设置约束条件，个人群样本量 = 白天电话数 * 白天接电话概率 + 晚天电话数 * 晚天接电话概率计算，晚上打电话比例 = 晚上打电话数 /(白天打电话数 + 晚上打电话数)。

![](https://pic2.zhimg.com/v2-e2006c6c364a4ae60537c1047745c11f_r.jpg)

规划求解的设置如下图所示。点击求解可以得到结果。

![](https://pic2.zhimg.com/v2-91f5423650ee8eb33387bf6e3ff0e9dd_r.jpg)

找到一个最优解，如下图所示，需要白天打 500 个电话，晚上打 250 个电话，所有约束条件均满足，并且总成本最低。

![](https://pic4.zhimg.com/v2-37c1f6c4fdc470b5a62d9171863aa511_r.jpg)

但其实最优解跟设置的初始参数是有关的。并不一定有解，也并不一定单次运行下的最优解是全局最优解。

比如，我们将初始参数设置是 0 和 1 时（白天打电话数量为 0，晚上打电话数量为 1），结果如下，找不到有用的解，电话数量已经迭代到几千万次了。

这就要求，设置初始参数时不能过于随意。比如这个案例下，单个电话成本，晚上比白天打电话贵 50%，但接听电话的概率整体没有高那么多（95/80-1=19%），明显白天打电话更为划算，所以设置初始参数时，要把白天电话数设置成比晚上电话数更大。

![](https://pic4.zhimg.com/v2-cbe34463d8d0ad917708b5f6d558c037_r.jpg)