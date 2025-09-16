// SPDX-License-Identifier: MIT
pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading

import "hardhat/console.sol";
import "./ExampleExternalContract.sol";

contract Staker {
    ExampleExternalContract public exampleExternalContract;
    mapping(address => uint256) public balances;
    uint256 public constant threshold = 1e18;
    uint256 public stakeDeadline;

    // events
    event Stake(address indexed, uint256);
    event Withdraw(address indexed, uint256);

    constructor(address exampleExternalContractAddress) {
        exampleExternalContract = ExampleExternalContract(exampleExternalContractAddress);
        stakeDeadline = block.timestamp + 30 seconds;
    }

    // Collect funds in a payable `stake()` function and track individual `balances` with a mapping:
    // (Make sure to add a `Stake(address,uint256)` event and emit it for the frontend `All Stakings` tab to display)
    function stake() public payable {
        balances[msg.sender] += msg.value;
        emit Stake(msg.sender, msg.value);

        if(address(this).balance > threshold && deadlineIsMet()) {
            exampleExternalContract.complete{value: address(this).balance}();
        }
    }

    // After some `deadline` allow anyone to call an `execute()` function
    // If the deadline has passed and the threshold is met, it should call `exampleExternalContract.complete{value: address(this).balance}()`
    function execute() public {
        require(deadlineIsMet(), "Can't execute, deadline not met");
        require(exampleExternalContract.completed(), "Already completed");

        if(deadlineIsPassed() && threshHoldIsMet()) {
            exampleExternalContract.complete{value: address(this).balance}();
        }
    }

    // Add a `timeLeft()` view function that returns the time left before the deadline for the frontend
    function timeLeft() public view returns (uint256) {
        if(deadlineIsPassed()) {
            return 0;
        } else {
            return stakeDeadline - block.timestamp;
        }
    }

    // Add the `receive()` special function that receives eth and calls stake()
    receive() external payable {
        stake();        
    }


    function withdraw() public {
        // If the `deadline` and `threshold` was not met, allow everyone to `withdraw` their balance
        require(deadlineIsMet(), "Deadline isn't met");
        require(!threshHoldIsMet(), "You can't withdraw");

        uint256 balance = balances[msg.sender];
        require(balance > 0, "Amount must be greater than zero"); // is this line neccessary?

        balances[msg.sender] = 0;
        payable(msg.sender).transfer(balance);
        emit Withdraw(msg.sender, balance);
    }

    function openForWithdraw() public view returns (bool) {
        return deadlineIsMet() && !threshHoldIsMet();
    }

    function deadlineIsMet() private view returns (bool) {
        return block.timestamp >= stakeDeadline;
    }

    function deadlineIsPassed() private view returns (bool) {
        return block.timestamp > stakeDeadline;
    }

    function threshHoldIsMet() private view returns (bool) {
        return address(this).balance >= threshold;
    }
}
