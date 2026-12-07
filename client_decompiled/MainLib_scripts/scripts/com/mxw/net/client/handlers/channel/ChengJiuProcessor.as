package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.chengjiu.ChengJiuGainedItem;
   import com.mxw.data.chengjiu.ChengJiuSearchItem;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class ChengJiuProcessor extends AbstractProcessor
   {
      
      public function ChengJiuProcessor()
      {
         super();
      }
      
      private function handleHideTitle(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var charId:int = 0;
         try
         {
            charId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onChengJiu_hideTitle(charId);
         }
      }
      
      public function requestChengJiuSearch(param1:int, param2:int, param3:int, param4:int) : void
      {
         var _loc5_:ByteArray = PacketCreator.getEmptyPacket();
         _loc5_.writeByte(0);
         _loc5_.writeInt(param1);
         _loc5_.writeInt(param2);
         _loc5_.writeInt(param3);
         _loc5_.writeInt(param4);
         sendPacket(SendOpCodes.CHENG_JIU,_loc5_);
      }
      
      private function handleSearchResult(param1:ByteArray) : void
      {
         var cnt:int = 0;
         var i:int = 0;
         var searchItem:ChengJiuSearchItem = null;
         var bytes:ByteArray = param1;
         var tabid:int = 0;
         var total:int = 0;
         var beginIndex:int = 0;
         var searchList:Array = new Array();
         try
         {
            tabid = bytes.readInt();
            total = bytes.readInt();
            beginIndex = bytes.readInt();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               searchItem = new ChengJiuSearchItem();
               searchItem.decode(bytes);
               searchList.push(searchItem);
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
            channelListener.onChengJiu_searchList(tabid,total,beginIndex,searchList);
         }
      }
      
      private function handleUpdateTitle(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var charId:int = 0;
         var title:String = null;
         try
         {
            charId = bytes.readInt();
            title = bytes.readUTF();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onChengJiu_updateTitle(charId,title);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.CHENG_JIU,this.handleChengJiuPacket)];
      }
      
      public function requestChengJiuGainedList() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(1);
         sendPacket(SendOpCodes.CHENG_JIU,_loc1_);
      }
      
      public function requestChengJiuHideTitle() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(3);
         sendPacket(SendOpCodes.CHENG_JIU,_loc1_);
      }
      
      private function handleGainedList(param1:ByteArray) : void
      {
         var cnt:int = 0;
         var i:int = 0;
         var item:ChengJiuGainedItem = null;
         var bytes:ByteArray = param1;
         var gainedList:Array = new Array();
         try
         {
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               item = new ChengJiuGainedItem();
               item.decode(bytes);
               gainedList.push(item);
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
            channelListener.onChengJiu_gainedList(gainedList);
         }
      }
      
      private function handleChengJiuPacket(param1:ByteArray) : void
      {
         var _loc2_:int = int(param1.readUnsignedByte());
         switch(_loc2_)
         {
            case 0:
               this.handleSearchResult(param1);
               break;
            case 1:
               this.handleGainedList(param1);
               break;
            case 2:
               this.handleUpdateChengJiu(param1);
               break;
            case 3:
               this.handleUpdateTitle(param1);
               break;
            case 4:
               this.handleHideTitle(param1);
         }
      }
      
      public function requestChengJiuUseTitle(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(2);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.CHENG_JIU,_loc3_);
      }
      
      private function handleUpdateChengJiu(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var tabid:int = 0;
         var index:int = 0;
         var gained:Boolean = false;
         var value:int = 0;
         try
         {
            tabid = bytes.readInt();
            index = bytes.readInt();
            gained = bytes.readBoolean();
            value = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onChengJiu_updateItem(tabid,index,gained,value);
         }
      }
   }
}

