package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.buff.SystemBuffStat;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class SystemBuffProcessor extends AbstractProcessor
   {
      
      public function SystemBuffProcessor()
      {
         super();
      }
      
      private function handleSystemBuffAction(param1:ByteArray) : void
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
               this.action_showBuff(bytes);
               break;
            case 1:
               this.action_removeBuff(bytes);
         }
      }
      
      private function action_showBuff(param1:ByteArray) : void
      {
         var buff:SystemBuffStat = null;
         var bytes:ByteArray = param1;
         try
         {
            buff = new SystemBuffStat();
            buff.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSysBuff_showBuff(buff);
         }
      }
      
      private function action_removeBuff(param1:ByteArray) : void
      {
         var type:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            type = int(bytes.readUnsignedByte());
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSysBuff_removeBuff(type);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.SYSTEM_BUF_ACTION,this.handleSystemBuffAction)];
      }
   }
}

