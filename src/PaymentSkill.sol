// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IERC20 {
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
    function decimals() external view returns (uint8);
    function symbol() external view returns (string memory);
}

contract PaymentSkill {

    event NativeTransferred(
        address indexed from,
        address indexed to,
        uint256 amount,
        string memo
    );

    event TokenTransferred(
        address indexed token,
        address indexed from,
        address indexed to,
        uint256 amount,
        string memo
    );

    event BatchTransferCompleted(
        address indexed sender,
        uint256 recipientCount,
        uint256 totalAmount
    );

    error ZeroAddress();
    error ZeroAmount();
    error InsufficientBalance();
    error TransferFailed();
    error ArrayLengthMismatch();
    error EmptyBatch();

    function sendNative(address to, string calldata memo) external payable {
        if (to == address(0)) revert ZeroAddress();
        if (msg.value == 0) revert ZeroAmount();

        (bool success, ) = to.call{value: msg.value}("");
        if (!success) revert TransferFailed();

        emit NativeTransferred(msg.sender, to, msg.value, memo);
    }

    function batchSendNative(
        address[] calldata recipients,
        uint256[] calldata amounts
    ) external payable {
        if (recipients.length == 0) revert EmptyBatch();
        if (recipients.length != amounts.length) revert ArrayLengthMismatch();

        uint256 total = 0;
        for (uint256 i = 0; i < amounts.length; i++) {
            total += amounts[i];
        }
        if (msg.value < total) revert InsufficientBalance();

        for (uint256 i = 0; i < recipients.length; i++) {
            if (recipients[i] == address(0)) revert ZeroAddress();
            if (amounts[i] == 0) revert ZeroAmount();

            (bool success, ) = recipients[i].call{value: amounts[i]}("");
            if (!success) revert TransferFailed();
        }

        emit BatchTransferCompleted(msg.sender, recipients.length, total);

        uint256 excess = msg.value - total;
        if (excess > 0) {
            (bool refunded, ) = msg.sender.call{value: excess}("");
            if (!refunded) revert TransferFailed();
        }
    }

    function sendToken(
        address token,
        address to,
        uint256 amount,
        string calldata memo
    ) external {
        if (token == address(0)) revert ZeroAddress();
        if (to == address(0)) revert ZeroAddress();
        if (amount == 0) revert ZeroAmount();

        bool success = IERC20(token).transferFrom(msg.sender, to, amount);
        if (!success) revert TransferFailed();

        emit TokenTransferred(token, msg.sender, to, amount, memo);
    }

    function getNativeBalance(address account) external view returns (uint256) {
        if (account == address(0)) revert ZeroAddress();
        return account.balance;
    }

    function getTokenBalance(address token, address account) external view returns (uint256) {
        if (token == address(0)) revert ZeroAddress();
        if (account == address(0)) revert ZeroAddress();
        return IERC20(token).balanceOf(account);
    }

    function getTokenInfo(address token) external view returns (string memory symbol, uint8 decimals) {
        if (token == address(0)) revert ZeroAddress();
        return (IERC20(token).symbol(), IERC20(token).decimals());
    }

    function estimateBatchTotal(uint256[] calldata amounts) external pure returns (uint256 total) {
        for (uint256 i = 0; i < amounts.length; i++) {
            total += amounts[i];
        }
    }

    receive() external payable {}
}
