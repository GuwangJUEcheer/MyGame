package com.mxw.uifl.api
{
   public interface IUIMain
   {
      
      function reverseDisplay(param1:String) : void;
      
      function showShopWindow(param1:Boolean = true) : void;
      
      function setCashShopVisible(param1:int = 0) : void;
      
      function closeNPCWindow() : void;
      
      function setStorageWindowVisible() : void;
      
      function setDOShow(param1:String, param2:Boolean) : void;
      
      function centerTwoWindow(param1:String, param2:String) : void;
      
      function bringMWindowToTop(param1:*) : void;
      
      function setTradeInviteBtnEnabled(param1:Boolean) : void;
      
      function resize() : void;
      
      function setTradeWindowVisible() : void;
      
      function setKeyboardWindowvisible() : void;
   }
}

