// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/AdvancedMes.sol";

contract AdvancedMesTest is Test {
    AdvancedMes public mes;
    
    // 模拟两个虚拟账户：一个合法的中国工人，一个没登记的恶意黑客
    address public worker = address(0x1111);
    address public hacker = address(0x2222);

    // 测试开始前的初始化：每次跑测试，都会先部署一个新的合约
    function setUp() public {
        mes = new AdvancedMes();
    }

    // 【测试用例 1】：测试正常的登记与报工流程
    function test_NormalReport() public {
        // 1. 老大登记这个工人
        mes.registerWorker(worker);

        // 2. 切换身份：假装接下来的动作是由 worker 账号点按钮发出的
        vm.prank(worker);
        
        // 3. 工人报工：产量 100
        mes.reportProduction(100);

        // 4. 断言验证：去账本里查，他的产量是不是真的变成了 100？如果不是，测试直接熔断报错！
        assertEq(mes.workerProduction(worker), 100);
    }

    // 【测试用例 2】：测试黑客越权报工，系统是否能自动拦截
    function test_HackerCannotReport() public {
        // 1. 切换身份：假装接下来的动作是由 hacker 发出的（他没有被登记）
        vm.prank(hacker);

        // 2. 告诉 Foundry：我预期下一行代码必然会触发 require 报错！如果它没报错，反而说明系统有漏洞，测试失败！
        vm.expectRevert("You are not a registered worker");

        // 3. 黑客企图报工 500
        mes.reportProduction(500);
    }
}