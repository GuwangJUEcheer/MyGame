package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.baoxiang.BaoXiang;
   import com.mxw.data.item.ItemList;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class BaoXiangProcessor extends AbstractProcessor
   {
      
      public function BaoXiangProcessor()
      {
         super();
      }
      
      private function action_BaoXiangSpawn(param1:ByteArray) : void
      {
         var baoxiang:BaoXiang = null;
         var bytes:ByteArray = param1;
         try
         {
            baoxiang = new BaoXiang();
            baoxiang.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onBaoXiang_spawn(baoxiang);
         }
      }
      
      public function requestBaoXiang_close(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.BAO_XIANG_ACTION,_loc2_);
      }
      
      public function requestBaoXiang_getItem(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(2);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.BAO_XIANG_ACTION,_loc3_);
      }
      
      private function action_BaoXiangUpdateItems(param1:ByteArray) : void
      {
         var baoxiangOid:int = 0;
         var items:ItemList = null;
         var bytes:ByteArray = param1;
         try
         {
            baoxiangOid = bytes.readInt();
            items = new ItemList();
            items.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onBaoXiang_updateItems(baoxiangOid,items);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.BAO_XIANG_ACTION,this.handleBaoXiangAction)];
      }
      
      public function requestBaoXiang_open(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(0);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.BAO_XIANG_ACTION,_loc2_);
      }
      
      public function requestBaoXiang_getAll(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(3);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.BAO_XIANG_ACTION,_loc2_);
      }
      
      private function action_BaoXiangUpdateStatus(param1:ByteArray) : void
      {
         var baoxiangOid:int = 0;
         var open:Boolean = false;
         var bytes:ByteArray = param1;
         try
         {
            baoxiangOid = bytes.readInt();
            open = bytes.readBoolean();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onBaoXiang_updateStatus(baoxiangOid,open);
         }
      }
      
      private function handleBaoXiangAction(param1:ByteArray) : void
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
               this.action_BaoXiangSpawn(bytes);
               break;
            case 1:
               this.action_BaoXiangkill(bytes);
               break;
            case 2:
               this.action_BaoXiangUpdateStatus(bytes);
               break;
            case 3:
               this.action_BaoXiangUpdateItems(bytes);
         }
      }
      
      private function action_BaoXiangkill(param1:ByteArray) : void
      {
         var baoxiangOid:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            baoxiangOid = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onBaoXiang_destory(baoxiangOid);
         }
      }
   }
}

