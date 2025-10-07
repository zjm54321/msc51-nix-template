add_rules("mode.debug", "mode.release")
add_rules("plugin.compile_commands.autoupdate", {outputdir = "build"})

-- 芯片内存参数（按需改）
local xram_size = 0  
local iram_size = 256  
local code_size = 8192 
local chip = ""
local runner = ""


-- 工具链/架构
set_toolchains("sdcc")
set_arch("mcs51")

-- 库目标：公开 include/ 头，编译 lib/ 源码
target("lib")
    set_kind("static")
    add_includedirs("include", {public = true})
    add_includedirs("lib/headers", {public = true})
    add_includedirs("lib", {public = false})
    add_files("lib/**.c")

-- 应用目标：依赖库并链接
target("mcs51")
    set_kind("binary")
    add_deps("lib")
    add_files("src/**.c")
    -- SDCC 相关优化/链接选项（按需启用/调整）
    add_ldflags("--model-small")
    add_ldflags("--xram-size "..xram_size)
    add_ldflags("--iram-size "..iram_size)
    add_ldflags("--code-size "..code_size)
    add_ldflags("--opt-code-size")
    add_cflags("--opt-code-size")

    before_build(function (target)
        local task = import("core.project.task")
        task.run("format")
    end)


task("clean")
    on_run(function ()
        os.tryrm("build")
        print("Clean all build files.")
    end)
    set_menu {
        usage = "xmake clean",
        description = "Clean all build files.",
    }

task("format")
    on_run(function ()
        import("core.base.option")
        import("lib.detect.find_tool")
        
        local tool = find_tool("clang-format")
        if not tool then
            raise("clang-format not found!")
        end
        
        local files = option.get("files") or {"src/**.c", "include/**.h|include/headers/**.h"}
        for _, pattern in ipairs(files) do
            local filelist = os.files(pattern)
            for _, file in ipairs(filelist) do
                os.execv(tool.program, {"-i", file})
            end
        end
        print("Formatted files.")
    end)
    
    set_menu {
        usage = "xmake format [options]",
        description = "格式化代码文件",
        options = {
            {'f', "files", "vs", nil, "要格式化的文件模式"}
        }
    }