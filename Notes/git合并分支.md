+一、合并分支
1、更新本地master为最新版
git fetch origin

git merge origin/master

2、切换到你要合并到 master 的功能分支，并更新它
git checkout <你的功能分支名>

git fetch origin

git merge origin/<你的功能分支名>

3、执行合并操作
git checkout master

git merge <你的功能分支名>



①：强制切换分支：git checkout -f <分支名>
②：解决冲突保留版本内容选择
	git checkout --ours -- <file>   # 保留当前分支版本
	git checkout --theirs -- <file> # 保留合并分支版本

二、解决冲突

1、如果合并过程中出现了冲突！！！
如果在执行 `git merge` 时出现冲突提示，不要慌张，这是多人协作中的常见情况。当两个分支修改了同一文件的同一位置时，Git 会停下来，需要手动介入处理[-17](https://developer.aliyun.com/article/1618803)。

处理流程如下：

1. **查看冲突文件**：使用 `git status` 命令，Git 会列出所有发生冲突的文件。
    
2. **手动解决冲突**：
    
    - 打开冲突文件，你会看到类似下面的标记：
        
        text
        
        复制
        
        下载
        
        <<<<<<< HEAD
        这里是当前分支（master）的修改内容
        =======
        这里是正在合并的分支的修改内容
        >>>>>>> feature-branch
        
    - 你需要决定保留哪部分内容，或者将它们整合。同时删除 `<<<<<<< HEAD`、`=======`、`>>>>>>> feature-branch` 这些标记。

2、 当所有冲突解决完毕后，需要进行git add 提交对应的文件后推送即可

3、
## ⚡ 方法二：冲突发生后，批量接受所有文件的 `theirs` 版本

当你已经执行了 `git merge` 并提示有冲突，你想一次性把所有冲突文件都改为“合并分支”的版本。

### 命令（在项目根目录执行）

bash

复制

下载

# 1. 将所有冲突文件强制改为合并分支的版本
git checkout --theirs -- .
# 2. 将这些改动标记为已解决
git add .
# 3. 完成合并提交
git commit
## 🧩 方法三：仅对特定类型或路径的文件使用 theirs

如果不想应用全量，可以指定文件或文件夹：

bash

复制

下载

# 对 src/ 目录下所有冲突文件使用 theirs
git checkout --theirs -- src/
# 对特定文件使用 theirs
git checkout --theirs -- path/to/file.txt