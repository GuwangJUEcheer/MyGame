package com.mxw.app
{
   public interface IAppHandler
   {
      
      function onConnectionLost(param1:String) : void;
      
      function onConnectionEstablished(param1:String) : void;
      
      function onCommand(param1:String, param2:String, param3:Array) : void;
      
      function onAuthSuccess(param1:String) : void;
   }
}

