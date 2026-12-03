package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.exchange.ExchangeItem;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class ExchangeProcessor extends AbstractProcessor
   {
      
      public function ExchangeProcessor()
      {
         super();
      }
      
      public function requestExchange_exchange(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(2);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.EXCHANGE_ACTION,_loc2_);
      }
      
      private function handleExchangeAction(param1:ByteArray) : void
      {
         var cmd:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            cmd = int(bytes.readUnsignedByte());
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(cmd)
         {
            case 0:
               this.handleAction_listAll(bytes);
               break;
            case 1:
               this.handleAction_listSearch(bytes);
               break;
            case 2:
               this.handleAction_updateOne(bytes);
         }
      }
      
      private function handleAction_listAll(param1:ByteArray) : void
      {
         var list:Array = null;
         var cnt:int = 0;
         var i:int = 0;
         var item:ExchangeItem = null;
         var bytes:ByteArray = param1;
         try
         {
            list = new Array();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               item = new ExchangeItem();
               item.decode(bytes);
               list.push(item);
               i++;
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onExchange_allList(list);
         }
      }
      
      public function requestExchange_search(param1:String) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         _loc2_.writeUTF(param1);
         sendPacket(SendOpCodes.EXCHANGE_ACTION,_loc2_);
      }
      
      public function requestExchange_listAll() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.EXCHANGE_ACTION,_loc1_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.EXCHANGE_ACTION,this.handleExchangeAction)];
      }
      
      private function handleAction_updateOne(param1:ByteArray) : void
      {
         var sn:int = 0;
         var totalEx:int = 0;
         var singleEx:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            sn = bytes.readInt();
            totalEx = bytes.readInt();
            singleEx = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onExchange_updateItemInfo(sn,totalEx,singleEx);
         }
      }
      
      private function handleAction_listSearch(param1:ByteArray) : void
      {
         var list:Array = null;
         var cnt:int = 0;
         var i:int = 0;
         var item:ExchangeItem = null;
         var bytes:ByteArray = param1;
         try
         {
            list = new Array();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               item = new ExchangeItem();
               item.decode(bytes);
               list.push(item);
               i++;
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onExchange_searchList(list);
         }
      }
   }
}

