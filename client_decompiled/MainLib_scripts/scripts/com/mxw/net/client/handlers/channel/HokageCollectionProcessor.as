package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class HokageCollectionProcessor extends AbstractProcessor
   {
      
      public function HokageCollectionProcessor()
      {
         super();
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.HOKAGE_COLLECTION,this.handleHokageCollection)];
      }
      
      public function requestInfo() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.HOKAGE_COLLECTION,_loc1_);
      }
      
      public function requestStore(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(1);
         _loc3_.writeInt(param1);
         _loc3_.writeByte(param2);
         sendPacket(SendOpCodes.HOKAGE_COLLECTION,_loc3_);
      }
      
      public function requestRemove(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(2);
         _loc3_.writeInt(param1);
         _loc3_.writeByte(param2);
         sendPacket(SendOpCodes.HOKAGE_COLLECTION,_loc3_);
      }
      
      public function requestEquip(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(6);
         _loc3_.writeInt(param1);
         _loc3_.writeByte(param2);
         sendPacket(SendOpCodes.HOKAGE_COLLECTION,_loc3_);
      }
      
      public function requestClaimReward(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(3);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.HOKAGE_COLLECTION,_loc2_);
      }
      
      public function requestRewardInfo() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(4);
         sendPacket(SendOpCodes.HOKAGE_COLLECTION,_loc1_);
      }
      
      public function requestSetChatColor(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(5);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.HOKAGE_COLLECTION,_loc3_);
      }
      
      private function handleHokageCollection(param1:ByteArray) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:Object = null;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         var _loc14_:Object = null;
         try
         {
            _loc2_ = int(param1.readUnsignedByte());
            if(_loc2_ == 0)
            {
               _loc3_ = {};
               _loc3_.roleCatalog = [];
               _loc3_.petCatalog = [];
               _loc3_.roleCollected = [];
               _loc3_.petCollected = [];
               _loc4_ = param1.readInt();
               _loc5_ = 0;
               while(_loc5_ < _loc4_)
               {
                  _loc3_.roleCatalog.push(param1.readInt());
                  _loc5_++;
               }
               _loc6_ = param1.readInt();
               _loc7_ = 0;
               while(_loc7_ < _loc6_)
               {
                  _loc3_.petCatalog.push(param1.readInt());
                  _loc7_++;
               }
               _loc8_ = param1.readInt();
               _loc5_ = 0;
               while(_loc5_ < _loc8_)
               {
                  _loc3_.roleCollected.push(param1.readInt());
                  _loc5_++;
               }
               _loc8_ = param1.readInt();
               _loc5_ = 0;
               while(_loc5_ < _loc8_)
               {
                  _loc3_.petCollected.push(param1.readInt());
                  _loc5_++;
               }
               if(param1.bytesAvailable >= 12)
               {
                  _loc3_.roleCharm = param1.readInt();
                  _loc3_.petCharm = param1.readInt();
                  _loc3_.totalCharm = param1.readInt();
               }
               if(channelListener)
               {
                  channelListener.onHokageCollectionInfo(_loc3_);
               }
            }
            else if(_loc2_ == 1)
            {
               _loc3_ = {};
               if(param1.bytesAvailable >= 12)
               {
                  _loc3_.roleCharm = param1.readInt();
                  _loc3_.petCharm = param1.readInt();
                  _loc3_.totalCharm = param1.readInt();
               }
               if(param1.bytesAvailable >= 4)
               {
                  _loc3_.rewardList = [];
                  _loc9_ = param1.readInt();
                  _loc5_ = 0;
                  while(_loc5_ < _loc9_ && param1.bytesAvailable >= 10)
                  {
                     _loc10_ = {};
                     _loc10_.rewardId = param1.readInt();
                     _loc10_.needCharm = param1.readInt();
                     _loc10_.claimed = param1.readUnsignedByte() == 1;
                     _loc10_.canGain = param1.readUnsignedByte() == 1;
                     _loc10_.items = [];
                     if(param1.bytesAvailable >= 4)
                     {
                        _loc11_ = param1.readInt();
                        _loc7_ = 0;
                        while(_loc7_ < _loc11_ && param1.bytesAvailable >= 9)
                        {
                           _loc12_ = param1.readInt();
                           _loc10_.items.push({
                              "itemId":_loc12_,
                              "count":param1.readInt(),
                              "bind":param1.readUnsignedByte()
                           });
                           _loc7_++;
                        }
                     }
                     _loc3_.rewardList.push(_loc10_);
                     _loc5_++;
                  }
               }
               if(param1.bytesAvailable >= 4)
               {
                  _loc3_.chatColorOptions = [];
                  _loc13_ = param1.readInt();
                  _loc7_ = 0;
                  while(_loc7_ < _loc13_ && param1.bytesAvailable >= 25)
                  {
                     _loc14_ = {};
                     _loc14_.rewardId = param1.readInt();
                     _loc14_.needCharm = param1.readInt();
                     _loc14_.unlocked = param1.readUnsignedByte() == 1;
                     _loc14_.optionName = param1.readUTF();
                     _loc14_.prefixText = param1.readUTF();
                     _loc14_.prefixColor = param1.readUnsignedInt();
                     _loc14_.nameColor = param1.readUnsignedInt();
                     _loc14_.textColor = param1.readUnsignedInt();
                     _loc3_.chatColorOptions.push(_loc14_);
                     _loc7_++;
                  }
               }
               if(param1.bytesAvailable >= 8)
               {
                  _loc3_.selectedNameColorRewardId = param1.readInt();
                  _loc3_.selectedTextColorRewardId = param1.readInt();
               }
               if(channelListener)
               {
                  _loc3_.rewardInfoOnly = true;
                  channelListener.onHokageCollectionInfo(_loc3_);
               }
            }
         }
         catch(error:Error)
         {
            reportDecodingError(error);
         }
      }
   }
}

