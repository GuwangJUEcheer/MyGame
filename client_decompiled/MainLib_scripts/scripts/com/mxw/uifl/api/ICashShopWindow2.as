package com.mxw.uifl.api
{
   public interface ICashShopWindow2
   {
      
      function updateBandMoney(param1:int) : void;
      
      function updateGoodInfo(param1:int, param2:Object) : void;
      
      function updateCashAndPoints(param1:int) : void;
      
      function setCashShopBodyData(param1:int, param2:Array) : void;
      
      function setSearchData(param1:int, param2:Array) : void;
      
      function requestCashMoney() : void;
   }
}

