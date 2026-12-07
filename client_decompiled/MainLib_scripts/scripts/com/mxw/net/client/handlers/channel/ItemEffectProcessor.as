package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.utils.DataUtil;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class ItemEffectProcessor extends AbstractProcessor
   {
      
      public function ItemEffectProcessor()
      {
         super();
      }
      
      private function requestItemMisc(param1:int, param2:Object) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeShort(param1);
         DataUtil.writeObjectAsBuffer(_loc3_,param2);
         sendPacket(SendOpCodes.ITEM_MISC,_loc3_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.ZIDONG_XIAOHAO,this.handleZidongXiaohao),new RegisterInfo(ReceiveOpCodes.SHUANGBEI,this.handleUpdateShuangbeiState),new RegisterInfo(ReceiveOpCodes.SHUXING,this.handleUpdateShuxingState),new RegisterInfo(ReceiveOpCodes.ITEM_MISC,this.handleItemMisc),new RegisterInfo(ReceiveOpCodes.STONE_MERGE,this.handleStoneMerge)];
      }
      
      private function handleItemMisc(param1:ByteArray) : void
      {
         var action:int = 0;
         var data:Object = null;
         var bytes:ByteArray = param1;
         try
         {
            action = bytes.readShort();
            data = DataUtil.readBufferAsObject(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            switch(action)
            {
               case 1:
                  channelListener.onItemMisc_ZhenqidanExtract(data);
            }
         }
      }
      
      private function handleUpdateShuxingState(param1:ByteArray) : void
      {
         var itemId:int = 0;
         var remainingSec:int = 0;
         var totalSec:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            itemId = bytes.readInt();
            remainingSec = bytes.readInt();
            totalSec = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpateShuxingState(itemId,remainingSec,totalSec);
         }
      }
      
      private function handleStoneMerge(param1:ByteArray) : void
      {
         var itemId:int = 0;
         var remainingSec:int = 0;
         var totalSec:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            itemId = bytes.readInt();
            remainingSec = bytes.readInt();
            totalSec = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpateStoneMerge(itemId,remainingSec,totalSec);
         }
      }
      
      protected function handleZidongXiaohao(param1:ByteArray) : void
      {
         var itemId:int = 0;
         var remaining:int = 0;
         var total:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            itemId = bytes.readInt();
            remaining = bytes.readInt();
            total = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onZidongXiaohao(itemId,remaining,total);
         }
      }
      
      private function handleUpdateShuangbeiState(param1:ByteArray) : void
      {
         var type:int = 0;
         var rate:int = 0;
         var itemId:int = 0;
         var remainingSec:int = 0;
         var totalSec:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            type = bytes.readByte();
            rate = bytes.readByte();
            itemId = bytes.readInt();
            remainingSec = bytes.readInt();
            totalSec = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpateShuangbeiState(type,rate,itemId,remainingSec,totalSec);
         }
      }
      
      public function requestZhenqidanExtract(param1:Object) : void
      {
         this.requestItemMisc(1,param1);
      }
   }
}

