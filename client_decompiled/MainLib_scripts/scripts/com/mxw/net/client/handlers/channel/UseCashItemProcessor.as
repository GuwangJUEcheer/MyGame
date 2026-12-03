package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import flash.utils.ByteArray;
   
   public final class UseCashItemProcessor extends AbstractProcessor
   {
      
      public function UseCashItemProcessor()
      {
         super();
      }
      
      public function requestMultiExpGain(param1:int, param2:int, param3:int, param4:int) : void
      {
         var _loc5_:ByteArray = this.getCommonRequestHeader(param1,param2);
         _loc5_.writeByte(param1);
         _loc5_.writeInt(param2);
         _loc5_.writeInt(param3);
         _loc5_.writeInt(param4);
         sendPacket(SendOpCodes.USE_CASH_ITEM,_loc5_);
      }
      
      public function requestTeleportRockPlayerName(param1:int, param2:int, param3:int, param4:String) : void
      {
         var _loc5_:ByteArray = this.getCommonRequestHeader(param1,param2);
         _loc5_.writeByte(param3);
         _loc5_.writeUTF(param4);
         sendPacket(SendOpCodes.USE_CASH_ITEM,_loc5_);
      }
      
      public function requestApSpReset(param1:int, param2:int, param3:int, param4:int) : void
      {
         var _loc5_:ByteArray = this.getCommonRequestHeader(param1,param2);
         _loc5_.writeInt(param4);
         _loc5_.writeInt(param3);
         sendPacket(SendOpCodes.USE_CASH_ITEM,_loc5_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [];
      }
      
      public function requestTeleportRockMapId(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:ByteArray = this.getCommonRequestHeader(param1,param2);
         _loc4_.writeByte(0);
         _loc4_.writeInt(param3);
         sendPacket(SendOpCodes.USE_CASH_ITEM,_loc4_);
      }
      
      public function requestSendNote(param1:int, param2:int, param3:String, param4:String) : void
      {
         var _loc5_:ByteArray = this.getCommonRequestHeader(param1,param2);
         _loc5_.writeUTF(param3);
         _loc5_.writeUTF(param4);
         sendPacket(SendOpCodes.USE_CASH_ITEM,_loc5_);
      }
      
      private function getCommonRequestHeader(param1:int, param2:int) : ByteArray
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeShort(param1);
         _loc3_.writeInt(param2);
         return _loc3_;
      }
      
      public function requestCopyEnergeBean(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:ByteArray = this.getCommonRequestHeader(param1,param2);
         _loc4_.writeByte(param1);
         _loc4_.writeInt(param2);
         _loc4_.writeInt(param3);
         sendPacket(SendOpCodes.USE_CASH_ITEM,_loc4_);
      }
   }
}

