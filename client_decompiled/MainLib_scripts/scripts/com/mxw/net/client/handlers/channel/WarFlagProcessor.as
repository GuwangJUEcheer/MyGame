package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.war.WarFlag;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class WarFlagProcessor extends AbstractProcessor
   {
      
      public function WarFlagProcessor()
      {
         super();
      }
      
      private function handleAction_destoryFlag(param1:ByteArray) : void
      {
         var objectId:int = 0;
         var mapId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            objectId = bytes.readInt();
            mapId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarFlag_destory(objectId,mapId);
         }
      }
      
      private function handleWarFlagAction(param1:ByteArray) : void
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
               this.handleAction_spawnFlag(bytes);
               break;
            case 1:
               this.handleAction_destoryFlag(bytes);
               break;
            case 2:
               this.handleAction_updateFlag(bytes);
         }
      }
      
      private function handleAction_updateFlag(param1:ByteArray) : void
      {
         var objectId:int = 0;
         var color:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            objectId = bytes.readInt();
            color = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarFlag_update(objectId,color);
         }
      }
      
      private function handleAction_spawnFlag(param1:ByteArray) : void
      {
         var flag:WarFlag = null;
         var bytes:ByteArray = param1;
         try
         {
            flag = new WarFlag();
            flag.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarFlag_spawn(flag);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.WAR_FLAG,this.handleWarFlagAction)];
      }
   }
}

