package com.mxw.net.client
{
   import com.mxw.data.ServerMessage;
   
   public interface IBaseClientListener
   {
      
      function onConnectionLost() : void;
      
      function onFlashEffect(param1:int) : void;
      
      function onPingTimeStamp(param1:Number) : void;
      
      function onVersionOK() : void;
      
      function onVersionFailed() : void;
      
      function onServerMessage(param1:ServerMessage) : void;
      
      function onConnection() : void;
      
      function onDecodingError(param1:Error) : void;
   }
}

