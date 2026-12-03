package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.item.ItemCodec;
   import com.mxw.data.item.ItemSortInfo;
   import com.mxw.data.storage.OpenStorageInfo;
   import com.mxw.data.storage.UpdateCocoNutsStorageInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public final class StorageProcessor extends AbstractProcessor
   {
      
      public function StorageProcessor()
      {
         super();
      }
      
      protected function handleOpenStoragePacket(param1:ByteArray) : void
      {
         var storageAction:int = 0;
         var openStorage:OpenStorageInfo = null;
         var coconutsStorage:UpdateCocoNutsStorageInfo = null;
         var codec:ItemCodec = null;
         var slot:int = 0;
         var slots:int = 0;
         var cocoNuts:Number = NaN;
         var items:Array = null;
         var type:int = 0;
         var itm:ItemSortInfo = null;
         var bytes:ByteArray = param1;
         var callback:Function = null;
         var params:Array = [];
         try
         {
            storageAction = bytes.readByte();
            if(storageAction == 1)
            {
               openStorage = new OpenStorageInfo();
               openStorage.decode(bytes);
               if(channelListener != null)
               {
                  callback = channelListener.onOpenStorage;
                  params.push(openStorage);
               }
            }
            else if(storageAction == 2)
            {
               if(channelListener != null)
               {
                  callback = channelListener.onStorageFull;
               }
            }
            else if(storageAction == 3)
            {
               coconutsStorage = new UpdateCocoNutsStorageInfo();
               coconutsStorage.decode(bytes);
               if(channelListener != null)
               {
                  callback = channelListener.onUpdateCocoNutsStorage;
                  params.push(coconutsStorage);
               }
            }
            else if(storageAction == 4)
            {
               codec = new ItemCodec();
               codec.decode(bytes);
               if(channelListener != null)
               {
                  callback = channelListener.onStorageUpdateItem;
                  params.push(codec.value);
               }
            }
            else if(storageAction == 5)
            {
               slot = 0;
               slot = bytes.readInt();
               if(channelListener != null)
               {
                  callback = channelListener.onStorageClearItem;
                  params.push(slot);
               }
            }
            else
            {
               if(storageAction != 6)
               {
                  throw new Error("invalid value");
               }
               items = new Array();
               slots = bytes.readInt();
               cocoNuts = bytes.readDouble();
               while(true)
               {
                  type = bytes.readByte();
                  if(type == 0)
                  {
                     break;
                  }
                  itm = new ItemSortInfo();
                  itm.decode(bytes);
                  items.push(itm);
               }
               if(channelListener != null)
               {
                  callback = channelListener.onStorageUpdate;
                  params.push(slots);
                  params.push(cocoNuts);
                  params.push(items);
               }
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null && callback != null)
         {
            callback.apply(channelListener,params);
         }
      }
      
      public function requestCloseStorage() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(8);
         sendPacket(SendOpCodes.STORAGE,_loc1_);
      }
      
      public function requestStoreInStorage(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(3);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.STORAGE,_loc3_);
      }
      
      public function requestStorageTakeMoney(param1:Number) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(5);
         _loc2_.writeDouble(param1);
         sendPacket(SendOpCodes.STORAGE,_loc2_);
      }
      
      public function requestStorateRemoveItem(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(6);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.STORAGE,_loc2_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.OPEN_STORAGE,this.handleOpenStoragePacket)];
      }
      
      public function requestStorageStoreMoney(param1:Number) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(4);
         _loc2_.writeDouble(param1);
         sendPacket(SendOpCodes.STORAGE,_loc2_);
      }
      
      public function requestTakeOutOfStorage(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(2);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.STORAGE,_loc3_);
      }
      
      public function requestStorageMove(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(1);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.STORAGE,_loc3_);
      }
   }
}

