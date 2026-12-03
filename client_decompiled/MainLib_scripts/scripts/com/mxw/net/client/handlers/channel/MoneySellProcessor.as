package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.MoneySellItem;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class MoneySellProcessor extends AbstractProcessor
   {
      
      public function MoneySellProcessor()
      {
         super();
      }
      
      private function handleMoneySellAction(param1:ByteArray) : void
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
               this.action_list(bytes);
               break;
            case 1:
               this.action_sellResult(bytes);
         }
      }
      
      public function requestMoneySell_search(param1:Boolean, param2:int, param3:int, param4:int) : void
      {
         var _loc5_:ByteArray = PacketCreator.getEmptyPacket();
         _loc5_.writeByte(0);
         _loc5_.writeByte(param1 ? 1 : 0);
         _loc5_.writeInt(param2);
         _loc5_.writeInt(param3);
         _loc5_.writeInt(param4);
         sendPacket(SendOpCodes.MONEY_SELL,_loc5_);
      }
      
      public function requestMoneySell_add(param1:Boolean, param2:int, param3:int, param4:int) : void
      {
         var _loc5_:ByteArray = PacketCreator.getEmptyPacket();
         _loc5_.writeByte(1);
         _loc5_.writeByte(param1 ? 1 : 0);
         _loc5_.writeInt(param2);
         _loc5_.writeInt(param3);
         _loc5_.writeInt(param4);
         sendPacket(SendOpCodes.MONEY_SELL,_loc5_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.MONEY_SELL,this.handleMoneySellAction)];
      }
      
      private function action_sellResult(param1:ByteArray) : void
      {
         var isJingBi:Boolean = false;
         var quantity:int = 0;
         var value:int = 0;
         var succ:Boolean = false;
         var bytes:ByteArray = param1;
         try
         {
            isJingBi = bytes.readBoolean();
            quantity = bytes.readInt();
            value = bytes.readInt();
            succ = bytes.readBoolean();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMoneySell_sellResult(isJingBi,quantity,value,succ);
         }
      }
      
      public function requestMoneySell_buy(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:ByteArray = PacketCreator.getEmptyPacket();
         _loc4_.writeByte(2);
         _loc4_.writeInt(param1);
         _loc4_.writeInt(param2);
         _loc4_.writeInt(param3);
         sendPacket(SendOpCodes.MONEY_SELL,_loc4_);
      }
      
      private function action_list(param1:ByteArray) : void
      {
         var price:int = 0;
         var isJingBi:Boolean = false;
         var quantity:int = 0;
         var begin:int = 0;
         var total:int = 0;
         var list:Array = null;
         var cnt:int = 0;
         var i:int = 0;
         var item:MoneySellItem = null;
         var bytes:ByteArray = param1;
         try
         {
            price = bytes.readInt();
            isJingBi = bytes.readBoolean();
            quantity = bytes.readInt();
            begin = bytes.readInt();
            total = bytes.readInt();
            list = new Array();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               item = new MoneySellItem();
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
            channelListener.onMoneySell_list(price,isJingBi,quantity,begin,total,list);
         }
      }
   }
}

