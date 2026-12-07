package com.mxw.uifl.api
{
   public interface IItemWindow
   {
      
      function updateSlotData(param1:int, param2:int) : void;
      
      function addSlotsCount(param1:int) : void;
      
      function setGoldCoin(param1:Number) : void;
      
      function setSingleData(param1:Object) : void;
      
      function updateCurrentCategoryBagData() : void;
      
      function clearSlot(param1:int) : void;
      
      function setData() : void;
      
      function setCoolDownEffect(param1:int, param2:int, param3:int) : void;
   }
}

