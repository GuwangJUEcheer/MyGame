package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import flash.utils.ByteArray;
   
   public class HangProcessor extends AbstractProcessor
   {
      
      public function HangProcessor()
      {
         super();
      }
      
      public function requestStopHang() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(1);
         sendPacket(SendOpCodes.HANG_ACTION,_loc1_);
      }
      
      public function requestStartHang() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.HANG_ACTION,_loc1_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [];
      }
   }
}

