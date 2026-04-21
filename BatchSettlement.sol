// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IERC20 {
    function transfer(address to, uint value) external returns (bool);
    function transferFrom(address from, address to, uint value) external returns (bool);
}

contract BatchSettlement {
    function settleBatch(
        address[] calldata users,
        address tokenOut,
        uint[] calldata outputs
    ) external {
        require(users.length == outputs.length, "mismatch");

        for (uint i = 0; i < users.length; i++) {
            IERC20(tokenOut).transfer(users[i], outputs[i]);
        }
    }
}
