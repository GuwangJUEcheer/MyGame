package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.paihang.PaiHangInfo;
   import com.mxw.data.pve.PveEnterItem;
   import com.mxw.data.pve.PvePlayerInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class PveActionProcessor extends AbstractProcessor
   {
      
      public function PveActionProcessor()
      {
         super();
      }
      
      private function handleAction_enterList(param1:ByteArray) : void
      {
         var enters:Array = null;
         var cnt:int = 0;
         var i:int = 0;
         var level:int = 0;
         var can:Boolean = false;
         var item:PveEnterItem = null;
         var bytes:ByteArray = param1;
         try
         {
            enters = new Array();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               level = bytes.readInt();
               can = bytes.readBoolean();
               item = new PveEnterItem();
               item.level = level;
               item.canEnter = can;
               enters.push(item);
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
            channelListener.onPveEnterInfo(enters);
         }
      }
      
      public function requestPvePlayerInfo() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.PVE_ACTION,_loc1_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.PVE_ACTION,this.handlePvePacket)];
      }
      
      public function requestPveEnter(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.PVE_ACTION,_loc2_);
      }
      
      public function requestPvePaiHang() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(2);
         sendPacket(SendOpCodes.PVE_ACTION,_loc1_);
      }
      
      private function handleAction_playerPveInfo(param1:ByteArray) : void
      {
         var info:PvePlayerInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            info = new PvePlayerInfo();
            info.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPvePlayerInfo(info);
         }
      }
      
      private function handleAction_pvePaiHang(param1:ByteArray) : void
      {
         var items:Array = null;
         var cnt:int = 0;
         var i:int = 0;
         var info:PaiHangInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            items = new Array();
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
            channelListener.onPvePaiHangInfo(items);
         }
      }
      
      private function handlePvePacket(param1:ByteArray) : void
      {
         var action:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            action = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(action)
         {
            case 0:
               this.handleAction_playerPveInfo(bytes);
               break;
            case 1:
               this.handleAction_pvePaiHang(bytes);
               break;
            case 2:
               this.handleAction_enterList(bytes);
         }
      }
   }
}

