// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, console} from "forge-std/Test.sol";
import {PaymentSkill} from "../src/PaymentSkill.sol";

contract PaymentSkillTest is Test {
    PaymentSkill public skill;
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        skill = new PaymentSkill();
        vm.deal(alice, 10 ether);
    }

    function test_SendNative() public {
        uint256 bobBefore = bob.balance;

        vm.prank(alice);
        skill.sendNative{value: 1 ether}(bob, "test payment");

        assertEq(bob.balance, bobBefore + 1 ether);
    }

    function test_SendNative_EmitsEvent() public {
        vm.expectEmit(true, true, false, true);
        emit PaymentSkill.NativeTransferred(alice, bob, 1 ether, "hello");

        vm.prank(alice);
        skill.sendNative{value: 1 ether}(bob, "hello");
    }

    function test_SendNative_RevertZeroAddress() public {
        vm.prank(alice);
        vm.expectRevert(PaymentSkill.ZeroAddress.selector);
        skill.sendNative{value: 1 ether}(address(0), "");
    }

    function test_SendNative_RevertZeroAmount() public {
        vm.prank(alice);
        vm.expectRevert(PaymentSkill.ZeroAmount.selector);
        skill.sendNative{value: 0}(bob, "");
    }

    function test_BatchSendNative() public {
        address carol = makeAddr("carol");
        address[] memory recipients = new address[](2);
        uint256[] memory amounts = new uint256[](2);

        recipients[0] = bob;
        recipients[1] = carol;
        amounts[0] = 1 ether;
        amounts[1] = 2 ether;

        vm.prank(alice);
        skill.batchSendNative{value: 3 ether}(recipients, amounts);

        assertEq(bob.balance, 1 ether);
        assertEq(carol.balance, 2 ether);
    }

    function test_BatchSendNative_RefundsExcess() public {
        address[] memory recipients = new address[](1);
        uint256[] memory amounts = new uint256[](1);
        recipients[0] = bob;
        amounts[0] = 1 ether;

        uint256 aliceBefore = alice.balance;

        vm.prank(alice);
        skill.batchSendNative{value: 2 ether}(recipients, amounts);

        assertEq(alice.balance, aliceBefore - 1 ether);
    }

    function test_BatchSendNative_RevertMismatch() public {
        address[] memory recipients = new address[](2);
        uint256[] memory amounts = new uint256[](1);
        recipients[0] = bob;
        recipients[1] = alice;
        amounts[0] = 1 ether;

        vm.prank(alice);
        vm.expectRevert(PaymentSkill.ArrayLengthMismatch.selector);
        skill.batchSendNative{value: 1 ether}(recipients, amounts);
    }

    function test_GetNativeBalance() public view {
        uint256 balance = skill.getNativeBalance(alice);
        assertEq(balance, 10 ether);
    }

    function test_EstimateBatchTotal() public view {
        uint256[] memory amounts = new uint256[](3);
        amounts[0] = 1 ether;
        amounts[1] = 2 ether;
        amounts[2] = 3 ether;

        uint256 total = skill.estimateBatchTotal(amounts);
        assertEq(total, 6 ether);
    }
}
