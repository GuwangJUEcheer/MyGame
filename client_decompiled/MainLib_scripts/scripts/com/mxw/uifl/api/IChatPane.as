package com.mxw.uifl.api
{
   public interface IChatPane
   {
      
      function setWhisperInput(param1:String) : void;
      
      function addUnionChatText(param1:String, param2:String, param3:Boolean, param4:* = null) : void;
      
      function addGroupChatText(param1:String, param2:String, param3:Boolean, param4:* = null) : void;
      
      function addSendWhisperFailWarning(param1:String) : void;
      
      function addChatText(param1:String, param2:String, param3:Boolean, param4:* = null) : void;
      
      function addNNeapChatText(param1:String, param2:String, param3:Boolean, param4:* = null) : void;
      
      function addOfflineWarning(param1:String) : void;
      
      function addTroopChatText(param1:String, param2:String, param3:Boolean, param4:* = null) : void;
      
      function addWhisperText(param1:String, param2:uint, param3:String, param4:String, param5:Boolean, param6:* = null) : void;
   }
}

