// SPDX-License-Identifier: UNLICENSED
pragma solidity >=0.8.4 <0.9.0;


contract Ownable {
    address public owner;

    error NotTheOwner(string message);

    constructor() {
        owner = msg.sender;
    }
    modifier onlyOwner {
        _onlyOwner();
        _;
    }

    function _onlyOwner() internal view  {
        if (msg.sender != owner) {
            revert NotTheOwner("Not an owner");
        }
    }
}
