package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.paihang.PaiHangInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class PaiHangProcessor extends AbstractProcessor
   {
      
      public function PaiHangProcessor()
      {
         super();
      }
      
      public function requestPaiHangSearch(param1:int, param2:Boolean) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(0);
         _loc3_.writeInt(param1);
         _loc3_.writeByte(param2 ? 1 : 0);
         sendPacket(SendOpCodes.PAI_HANG,_loc3_);
      }
      
      private function handleHidePaiHangResult(param1:ByteArray) : void
      {
         var cnt:int = 0;
         var i:int = 0;
         var info:PaiHangInfo = null;
         var bytes:ByteArray = param1;
         var tabId:int = 0;
         var rank:int = 0;
         var items:Array = new Array();
         try
         {
            tabId = bytes.readInt();
            rank = bytes.readInt();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               info = new PaiHangInfo();
               info.decode(bytes);
               items.push(info);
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
            channelListener.onPaiHang_hideResult(tabId,rank,items);
         }
      }
      
      private function handlePaiHangUpdateTitles(param1:ByteArray) : void
      {
         var cnt:int = 0;
         var i:int = 0;
         var title:int = 0;
         var bytes:ByteArray = param1;
         var charId:int = 0;
         var titles:Array = new Array();
         try
         {
            charId = bytes.readInt();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               title = bytes.readInt();
               titles.push(title);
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
            channelListener.onPaiHang_updateTitles(charId,titles);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.PEI_HANG,this.handlePaiHangPacket)];
      }
      
      private function handlePaiHangPacket(param1:ByteArray) : void
      {
         var _loc2_:int = int(param1.readUnsignedByte());
         switch(_loc2_)
         {
            case 0:
               this.handlePaiHangUpdateTitles(param1);
               break;
            case 1:
               this.handlePaiHangSearchResult(param1);
               break;
            case 2:
               this.handleHidePaiHangResult(param1);
         }
      }
      
      public function requestPaiHangHide(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.PAI_HANG,_loc2_);
      }
      
      private function handlePaiHangSearchResult(param1:ByteArray) : void
      {
         var cnt:int = 0;
         var i:int = 0;
         var info:PaiHangInfo = null;
         var bytes:ByteArray = param1;
         var tabId:int = 0;
         var bJiangHu:Boolean = true;
         var rank:int = 0;
         var items:Array = new Array();
         try
         {
            tabId = bytes.readInt();
            bJiangHu = bytes.readBoolean();
            rank = bytes.readInt();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               info = new PaiHangInfo();
               info.decode(bytes);
               items.push(info);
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
            channelListener.onPaiHang_searchResult(tabId,bJiangHu,rank,items);
         }
      }
   }
}

