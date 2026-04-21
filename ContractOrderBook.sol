// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./libraries/ECDSA.sol";

contract OrderBook {
    using ECDSA for bytes32;

    struct Order {
        address user;
        address tokenIn;
        address tokenOut;
        uint256 amountIn;
        uint256 minAmountOut;
        uint256 nonce;
        uint256 deadline;
    }

    mapping(bytes32 => bool) public executed;

    event OrderExecuted(bytes32 orderHash, address user);

    function hashOrder(Order memory order) public pure returns (bytes32) {
        return keccak256(
            abi.encode(
                order.user,
                order.tokenIn,
                order.tokenOut,
                order.amountIn,
                order.minAmountOut,
                order.nonce,
                order.deadline
            )
        );
    }

    function verify(
        Order memory order,
        bytes memory signature
    ) public pure returns (address) {
        bytes32 hash = hashOrder(order);
        return hash.toEthSignedMessageHash().recover(signature);
    }

    function executeOrder(
        Order memory order,
        bytes memory signature
    ) public {
        require(block.timestamp <= order.deadline, "expired");

        bytes32 hash = hashOrder(order);
        require(!executed[hash], "already executed");

        address signer = verify(order, signature);
        require(signer == order.user, "invalid sig");

        executed[hash] = true;

        emit OrderExecuted(hash, order.user);
    }
}
