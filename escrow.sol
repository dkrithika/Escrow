// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;
contract EscrowWithTwoConfirmations{
    address public escrowAgent;
    address public buyer;
    address public seller;
    uint public amount;
    uint public deadline;
    bool public sellerConfirmed;
    bool public buyerConfirmed;

   constructor(address _buyer,address _seller,uint _duration){
    escrowAgent = msg.sender;
    buyer = _buyer;
    seller = _seller;
    deadline = _duration + block.timestamp;
   }
   function deposit() public payable{
     require(msg.sender == buyer);
     require(block.timestamp<deadline,"");
     require(msg.value > 0,"");
     amount += msg.value;
   }
   function confirmByBuyer() public{
    require (msg.sender == buyer);
    buyerConfirmed = true;
   }
   function confirmSeller() public {
    require(msg.sender == seller);
    sellerConfirmed = true;
   }
   function release() public{
    require(msg.sender == escrowAgent);
    require(sellerConfirmed && buyerConfirmed);
    require(amount > 0,"");
    uint toTransfer = amount;
    amount = 0;
    payable(seller).transfer(toTransfer);
   }
   function refund() public{
    require(msg.sender == escrowAgent);
    require(!buyerConfirmed);
    require(block.timestamp > deadline);
    require(amount > 0,"");
    uint toTransfer = amount;
    amount = 0;
    payable(buyer).transfer(toTransfer);
   }
   function getTimeLeft() public  view returns (uint){
       if( block.timestamp > deadline){
        return 0;
       }
       return  deadline-block.timestamp;
   }
}
