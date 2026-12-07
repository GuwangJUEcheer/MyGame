package com.mxw.uifl.api
{
   import com.mxw.common.data.items.ItemData;
   
   public interface IEquipWindow
   {
      
      function showView() : void;
      
      function operationResultHandler(param1:Object) : void;
      
      function validateItem(param1:ItemData) : Boolean;
      
      function backItemToEquip() : void;
      
      function submitToHandle() : void;
      
      function updateView() : void;
   }
}

