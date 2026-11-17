package com.mxw.net.client.handlers
{
   import flash.utils.ByteArray;

   public class AbstractProcessor
   {
      public function getPacketHandlers() : Array { return null; }

      protected function reportDecodingError(param1:Error) : void { }

      protected function sendPacket(param1:int, param2:ByteArray) : void { }
   }
}
