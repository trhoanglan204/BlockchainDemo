pragma solidity ^0.8.7;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

contract PriceConsumerV3 {
    AggregatorV3Interface internal priceFeed;
    uint256 public constant STALE_PRICE_THRESHOLD = 12 hours;

    constructor() {
        priceFeed = AggregatorV3Interface(0x4B20993Bc481177ec7E8f571ceCaE8A9e22C02db);
    }


    /**
     * Returns the latest price
     */
    function getLatestPrice() public view returns (int) {
        (, int price, , , ) = priceFeed.latestRoundData();
        return price;
    }
}