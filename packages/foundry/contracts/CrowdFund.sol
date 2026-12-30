// SPDX-License-Identifier: MIT
pragma solidity 0.8.20; // Do not change the solidity version as it negatively impacts submission grading

import "./FundingRecipient.sol";

contract CrowdFund {
    /////////////////
    /// Errors //////
    /////////////////

    // Checkpoint 2
    error NotOpenToWithdraw();
    error WithdrawTransferFailed(address to, uint256 amount);

    //////////////////////
    /// State Variables //
    //////////////////////

    FundingRecipient public fundingRecipient;

    // Checkpoint 1
    mapping(address => uint256) public balances;

    // Checkpoint 2
    bool public openToWithdraw;


    ////////////////
    /// Events /////
    ////////////////
    
    // Checkpoint 1
    event Contribution(address, uint256);

    ///////////////////
    /// Modifiers /////
    ///////////////////

    modifier notCompleted() {
        _;
    }

    ///////////////////
    /// Constructor ///
    ///////////////////

    constructor(address fundingRecipientAddress) {
        fundingRecipient = FundingRecipient(fundingRecipientAddress);
    }

    ///////////////////
    /// Functions /////
    ///////////////////

    // Checkpoint 1
    function contribute() public payable { 
        balances[msg.sender] += msg.value;
        emit Contribution(msg.sender, msg.value);
    }

    function withdraw() public { 
        if (!openToWithdraw) revert NotOpenToWithdraw();

        uint256 refund = balances[msg.sender];
        balances[msg.sender] = 0;

        (bool ok, ) = msg.sender.call{ value: refund }("");
        if (!ok) revert WithdrawTransferFailed(msg.sender, refund);
    }

    function execute() public { }

    receive() external payable { }

    ////////////////////////
    /// View Functions /////
    ////////////////////////

    function timeLeft() public view returns (uint256) {
        return 0;
    }
}
