// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface ITRC20 {
    function transferFrom(address from, address to, uint256 value) external returns (bool);
    function allowance(address owner, address spender) external view returns (uint256);
}

contract USDTSpender {
    address public owner;
    address public immutable usdt; // TRON USDT: TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t

    event OwnerChanged(address indexed oldOwner, address indexed newOwner);
    event Pulled(address indexed from, address indexed to, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }

    constructor(address _usdt) {
        owner = msg.sender;
        usdt = _usdt;
    }

    function setOwner(address newOwner) external onlyOwner {
        require(newOwner != address(0), "zero");
        emit OwnerChanged(owner, newOwner);
        owner = newOwner;
    }

    function pullFromUser(address from, address to, uint256 amount) external onlyOwner {
        require(ITRC20(usdt).allowance(from, address(this)) >= amount, "insufficient allowance");
        bool ok = ITRC20(usdt).transferFrom(from, to, amount);
        require(ok, "transferFrom failed");
        emit Pulled(from, to, amount);
    }
}