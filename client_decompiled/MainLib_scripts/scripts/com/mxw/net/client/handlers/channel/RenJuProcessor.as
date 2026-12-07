package com.mxw.net.client.handlers.channel
{
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class RenJuProcessor extends AbstractProcessor
   {
      
      public function RenJuProcessor()
      {
         super();
      }
      
      public static function getInstance() : RenJuProcessor
      {
         return InstanceManager.createSingletonInstance(RenJuProcessor);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.RENJU,this.handleRenJuOperationResult)];
      }
      
      public function requestRenJuHeCheng() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(3);
         sendPacket(SendOpCodes.RENJU,_loc1_);
      }
      
      public function requestRenJuKaiGuang(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(0);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.RENJU,_loc3_);
      }
      
      public function requestRenJuResistance(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(4);
         _loc2_.writeByte(param1);
         sendPacket(SendOpCodes.RENJU,_loc2_);
      }
      
      private function handleRenJuOperationResult(param1:ByteArray) : void
      {
         var _loc2_:int = 0;
         try
         {
            _loc2_ = int(param1.readUnsignedByte());
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(_loc2_)
         {
            case 0:
               this.onRenJuKaiGuangResult(param1);
               break;
            case 3:
               this.onRenJuHeChengResult(param1);
         }
      }
      
      private function onRenJuKaiGuangResult(param1:ByteArray) : void
      {
         var _loc2_:int = 0;
         try
         {
            _loc2_ = param1.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onRenJuKaiGuangResult(_loc2_);
         }
      }
      
      private function onRenJuHeChengResult(param1:ByteArray) : void
      {
         var _loc2_:int = 0;
         try
         {
            _loc2_ = param1.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onRenJuHeChengResult(_loc2_);
         }
      }
   }
}

