package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.utils.DataUtil;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class BuffHeChengProcessor extends AbstractProcessor
   {
      
      public function BuffHeChengProcessor()
      {
         super();
      }
      
      private function requestBuffHeCheng_common(param1:int, param2:Object) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(param1);
         DataUtil.writeObjectAsBuffer(_loc3_,param2);
         sendPacket(SendOpCodes.BUFF_HECHENG,_loc3_);
      }
      
      private function onBuffHeCheng_showPanel(param1:Object) : void
      {
         if(channelListener)
         {
            channelListener.onBuffHeCheng_showPanel(param1);
         }
      }
      
      public function requestBuffHeCheng_makeBuff(param1:Object) : void
      {
         this.requestBuffHeCheng_common(1,param1);
      }
      
      private function handleBuffHeChengAction(param1:ByteArray) : void
      {
         var cmd:int = 0;
         var params:Object = null;
         var bytes:ByteArray = param1;
         try
         {
            cmd = bytes.readInt();
            params = DataUtil.readBufferAsObject(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(cmd)
         {
            case 1:
               this.onBuffHeCheng_showPanel(params);
               break;
            case 2:
               this.onBuffHeCheng_updateStatus(params);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.BUFF_HECHENG,this.handleBuffHeChengAction)];
      }
      
      private function onBuffHeCheng_updateStatus(param1:Object) : void
      {
         if(channelListener)
         {
            channelListener.onBuffHeCheng_updateStatus(param1);
         }
      }
   }
}

