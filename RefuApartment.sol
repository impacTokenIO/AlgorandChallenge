// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.8.30 < 0.9.0;

import "@openzeppelin/contracts/access/Ownable.sol";

// Version 0.01
contract Apartment is Ownable{

    bool private activated;
    bool private paused;
    bool private concluded;
    uint private commencementTimestamp;

// https://en.wikipedia.org/wiki/List_of_circulating_currencies
    enum currencyISOCodes { NONE, EUR, USD, AUD, GBP, XCD, XOF, NZD, NOK, XAF, ZAR, XPF, CLP, DKK, INR, RUB, TRY, CHF, BND, SGD, XCG, SHP, FKP, RSD}
    currencyISOCodes currencyISOCode;
    uint numberOfDecimals;

    uint private buyingPrice;
    uint private buyingTime;
    uint private sellingTime;
    uint private unitSize;
    uint private numberOfUnits;

    mapping(address account => uint256) private _contributions;

    constructor() Ownable(msg.sender){
        activated = false;
        paused = true;
        concluded = false;
        buyingPrice = 0;
        buyingTime = 0;
        sellingTime = 0;
        currencyISOCode = currencyISOCodes.NONE;
        numberOfDecimals = 0;
        unitSize = 0;
        numberOfUnits = 0;
    }

    function hasBeenActivated() public view returns (bool) {
        return activated;
    }

    function isActive() public view returns (bool) {
        return !paused;
    }

    function isPaused() public view returns (bool) {
        return paused;
    }

    function hasBeenConcluded() public view returns (bool) {
        return concluded;
    }


    function activate() public onlyOwner{
        require(!activated, "The apartment contract has already been activated.");
        require(currencyISOCode != currencyISOCodes.NONE, "Currency ISO code has to be set.");
        require(buyingPrice != 0, "Buying price has to be set.");
        require(numberOfUnits != 0, "Number of units has to be set.");
        require(unitSize != 0, "Unit size has to be set.");
        activated  = true;
        paused = false;
        commencementTimestamp = block.timestamp;
    }

    function resume() public onlyOwner{
        require(paused, "The apartment contract is not paused.");
        paused = false;
    }

    function pause() public onlyOwner{
        require(!paused, "The apartment contract is already paused.");
        paused = true;
    }

    function getCurrencyISOCode() public view returns(currencyISOCodes){
        return currencyISOCode;
    }

    function setCurrency(uint _currencyISOCode, uint _numberOfDecimals) public {
        require(currencyISOCode == currencyISOCodes.NONE, "Currency ISO code already set.");
        require(_currencyISOCode <= uint256(currencyISOCodes.RSD), "Invalid currency ISO code.");
        require(_numberOfDecimals <= 4, "Number of decimal has to be 4 or less (4 decimals being 0.0001).");
        setNumberOfDecimals(_numberOfDecimals);
        currencyISOCode = currencyISOCodes(_currencyISOCode);
    }

    function getNumberOfDecimals() public view returns(uint){
        return numberOfDecimals;
    }

    function setNumberOfDecimals(uint _numberOfDecimals) internal {
        require(numberOfDecimals == 0, "Number of decimals already set.");
        numberOfDecimals = _numberOfDecimals;
    }

    function getUnitSize() public view returns(uint){
        return unitSize;
    }

    function setUnitSize(uint _unitSize) public {
        require(unitSize == 0, "Unit size already set.");
        require(currencyISOCode != currencyISOCodes.NONE, "Currency ISO code has to be set.");
        require(_unitSize != 0, "Unit size has to be at least 1.");
        unitSize = _unitSize;
    }

    function getBuyingPrice() public view returns(uint){
        return buyingPrice;
    }

    function setBuyingPrice(uint _buyingPrice) public {
        require(currencyISOCode != currencyISOCodes.NONE, "Currency ISO code has to be set.");
        require(unitSize != 0, "Unit size has to be set.");
        require(_buyingPrice >= unitSize, "Buying price has to be equal to unit size or greater.");
        require(_buyingPrice == _buyingPrice/unitSize * unitSize, "Buying price has to be a multiple of unit size.");
        buyingPrice = _buyingPrice;
        numberOfUnits = _buyingPrice/unitSize;
    }

    function getNumberOfUnits() public view returns(uint){
        return numberOfUnits;
    }

    function contribute() public payable {
        _contributions[msg.sender] = msg.value;
    }

    function getContribution(address _beneficiary) public view returns(uint) {
        return _contributions[_beneficiary];
    }  

}