// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract AdvancedMes {
    address public owner;

    mapping(address => uint256) public workerProduction;
    mapping(address => bool) public isRegisteredWorker;

    // 【新增】：登记工人成功的事件通知
    event WorkerRegistered(address indexed worker);
    event ReportSuccess(address indexed worker, uint256 amount);

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Not the contract owner");
        _;
    }

    // 【优化】：登记新工人时，顺便抛出事件，堵住 Foundry 的警告嘴
    function registerWorker(address _worker) external onlyOwner {
        isRegisteredWorker[_worker] = true;
        emit WorkerRegistered(_worker); // 👈 就是加了这一行昭告天下
    }

    function reportProduction(uint256 _amount) external {
        require(isRegisteredWorker[msg.sender], "You are not a registered worker");
        require(_amount > 0, "Amount must be greater than 0");

        workerProduction[msg.sender] += _amount;
        emit ReportSuccess(msg.sender, _amount);
    }
}