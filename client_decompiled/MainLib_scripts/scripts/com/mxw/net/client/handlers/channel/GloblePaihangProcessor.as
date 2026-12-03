package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.kuafucharge.ChargeRankInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class GloblePaihangProcessor extends AbstractProcessor
   {
      
      public function GloblePaihangProcessor()
      {
         super();
      }
      
      private function handleGloblePaihangAction(param1:ByteArray) : void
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
               this.action_showPaihangList(bytes);
         }
      }
      
      public function requestGetPrize() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.GLOBLE_PAIHANG,_loc1_);
      }
      
      private function action_showPaihangList(param1:ByteArray) : void
      {
         var size:int = 0;
         var arr:Array = null;
         var i:int = 0;
         var info:ChargeRankInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            size = bytes.readInt();
            arr = [];
            i = 0;
            while(i < size)
            {
               info = new ChargeRankInfo();
               info.userId = bytes.readInt();
               info.jifen = bytes.readInt();
               info.decodeName(bytes.readUTF());
               arr.push(info);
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
            channelListener.onGloblePaihang_showPaihangList(arr);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.GLOBLE_PAIHANG,this.handleGloblePaihangAction)];
      }
      
      public function requestQueryPaihangList() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.GLOBLE_PAIHANG,_loc1_);
      }
   }
}

