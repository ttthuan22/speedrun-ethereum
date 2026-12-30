pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading
// SPDX-License-Identifier: MIT

import "@openzeppelin/contracts/access/Ownable.sol";
import "./YourToken.sol";

contract Vendor is Ownable {
    /////////////////
    /// Errors //////
    /////////////////

    // Checkpoint 2
    error InvalidEthAmount();
    error InsufficientVendorTokenBalance(uint256 available, uint256 required);

    //Checkpoint 3
    error EthTransferFailed(address to, uint256 amount);

    //Checkpoint 4
    error InvalidTokenAmount();
    error InsufficientVendorEthBalance(uint256 available, uint256 required);

    //////////////////////
    /// State Variables //
    //////////////////////

    YourToken public immutable yourToken;
    
    //Checkpoint 2:
    uint256 public constant tokensPerEth = 100;

    ////////////////
    /// Events /////
    ////////////////

    //Checkpoint 2
    event BuyTokens(address indexed buyer, uint256 amountOfETH, uint256 amountOfTokens);

    // Checkpoint 4
    event SellTokens(address indexed seller, uint256 amountOfTokens, uint256 amountOfETH);

    ///////////////////
    /// Constructor ///
    ///////////////////

    constructor(address tokenAddress) Ownable(msg.sender) {
        yourToken = YourToken(tokenAddress);
    }

    ///////////////////
    /// Functions /////
    ///////////////////

    //Checkpoint 2
    function buyTokens() external payable { 
        if (msg.value == 0) revert InvalidEthAmount();

        uint256 tokensOut = msg.value * tokensPerEth;
        uint256 stock = yourToken.balanceOf(address(this));
        if (stock < tokensOut) revert InsufficientVendorTokenBalance(stock, tokensOut);

        yourToken.transfer(msg.sender, tokensOut);
        emit BuyTokens(msg.sender, msg.value, tokensOut);
    }  

    //Checkpoint 3
    function withdraw() public onlyOwner { 
        uint256 amount = address(this).balance;
        (bool ok, ) = msg.sender.call{ value: amount }("");
        if (!ok) revert EthTransferFailed(msg.sender, amount);
    }

    //Checkpoint 4
    function sellTokens(uint256 amount) external { 
        if (amount == 0) revert InvalidTokenAmount();

        uint256 ethOut = amount / tokensPerEth;
        uint256 vendorEthBalance = address(this).balance;
        if (vendorEthBalance < ethOut) revert InsufficientVendorEthBalance(vendorEthBalance, ethOut);

        yourToken.transferFrom(msg.sender, address(this), amount);
        (bool ok,) = msg.sender.call{value: ethOut}("");
        if (!ok) revert EthTransferFailed(msg.sender, ethOut);

        emit SellTokens(msg.sender, amount, ethOut);
    }
}
