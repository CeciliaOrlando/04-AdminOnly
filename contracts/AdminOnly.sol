// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AdminOnly {
    address public owner;
    mapping(address => bool) public hasWithdrawn;
    
    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "AdminOnly: Only the contract owner can call this function.");
        _;
    }

    function transferOwnership(address _newOwner) public onlyOwner {
        require(_newOwner != address(0), "AdminOnly: New owner is the zero address.");
        owner = _newOwner;
    }
    
    function addTreasure() public payable onlyOwner {
    }

    function authorizeWithdrawal(address _user) public onlyOwner {
        hasWithdrawn[_user] = false;
    }

    function ownerWithdrawAll() public onlyOwner {
        uint amount = address(this).balance;
        require(amount > 0, "AdminOnly: No treasure left in the chest.");

        (bool success, ) = payable(owner).call{value: amount}("");
        require(success, "AdminOnly: Owner withdrawal failed.");
    }
    
    function withdrawTreasure() public {
        require(!hasWithdrawn[msg.sender], "AdminOnly: You have already withdrawn the treasure.");
        
        uint amount = address(this).balance;
        require(amount > 0, "AdminOnly: No treasure left in the chest.");

        hasWithdrawn[msg.sender] = true; 
        
        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "AdminOnly: Treasure withdrawal failed.");
    }
}