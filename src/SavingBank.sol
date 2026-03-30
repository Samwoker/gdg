// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract SavingsBank {
    // Events
    event Deposit(address indexed user, uint256 amount, uint256 timestamp);
    event Withdrawal(address indexed user, uint256 amount, uint256 timestamp);

    // State variables
    mapping(address => uint256) private balances;
    uint256 private totalBalance;

    // Bonus: Owner address for emergency withdrawal
    address public owner;

    // Bonus: Withdrawal cooldown mapping
    mapping(address => uint256) public lastWithdrawalTime;
    uint256 public constant WITHDRAWAL_COOLDOWN = 1 minutes;

    // Bonus: Minimum deposit requirement
    uint256 public constant MINIMUM_DEPOSIT = 0.001 ether;

    // Modifiers
    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    modifier hasSufficientBalance(uint256 amount) {
        require(balances[msg.sender] >= amount, "Insufficient balance");
        _;
    }

    modifier meetsMinimumDeposit() {
        require(
            msg.value >= MINIMUM_DEPOSIT,
            "Deposit below minimum requirement"
        );
        _;
    }

    modifier cooldownPeriod() {
        require(
            block.timestamp >=
                lastWithdrawalTime[msg.sender] + WITHDRAWAL_COOLDOWN,
            "Withdrawal cooldown active"
        );
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    // Deposit ETH
    function deposit() external payable meetsMinimumDeposit {
        require(msg.value > 0, "Cannot deposit zero");

        balances[msg.sender] += msg.value;
        totalBalance += msg.value;

        emit Deposit(msg.sender, msg.value, block.timestamp);
    }

    // Withdraw ETH
    function withdraw(
        uint256 amount
    ) external hasSufficientBalance(amount) cooldownPeriod {
        require(amount > 0, "Cannot withdraw zero");

        balances[msg.sender] -= amount;
        totalBalance -= amount;
        lastWithdrawalTime[msg.sender] = block.timestamp;

        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Transfer failed");

        emit Withdrawal(msg.sender, amount, block.timestamp);
    }

    // Check user's balance
    function getUserBalance(address user) external view returns (uint256) {
        return balances[user];
    }

    // Check contract's total balance
    function getTotalBalance() external view returns (uint256) {
        return totalBalance;
    }

    // Bonus: Emergency withdraw for owner
    function emergencyWithdraw() external onlyOwner {
        uint256 amount = totalBalance;
        totalBalance = 0;

        // Reset all user balances
        // Note: In a real scenario, this would need to handle individual balances carefully
        // This is a simplified emergency function

        (bool success, ) = payable(owner).call{value: amount}("");
        require(success, "Transfer failed");
    }

    // Receive function to accept ETH
    receive() external payable {
        deposit();
    }
}
