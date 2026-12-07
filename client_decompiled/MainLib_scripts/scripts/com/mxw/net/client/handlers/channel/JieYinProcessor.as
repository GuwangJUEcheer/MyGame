package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class JieYinProcessor extends AbstractProcessor
   {
      
      public function JieYinProcessor()
      {
         super();
      }
      
      public function action_showJieYinBuffEffect(param1:ByteArray) : void
      {
         var stage:int = 0;
         var duration:int = 0;
         var owned:int = 0;
         var nextStage:int = 0;
         var nextDuration:int = 0;
         var nextOwned:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            stage = bytes.readInt();
            duration = bytes.readInt();
            owned = bytes.readInt();
            nextStage = bytes.readInt();
            nextDuration = bytes.readInt();
            nextOwned = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onJieYin_showBuffEffect(stage,duration,owned,nextStage,nextDuration,nextOwned);
         }
      }
      
      private function handleJieYinAction(param1:ByteArray) : void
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
               this.action_UpdateJieYinStatus(bytes);
               break;
            case 1:
               this.action_showJieYinBuffEffect(bytes);
               break;
            case 2:
               this.action_JieYinEatUpResult(bytes);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.JIE_YIN,this.handleJieYinAction)];
      }
      
      public function requestJieYin_EatUp() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.JIE_YIN,_loc1_);
      }
      
      private function action_UpdateJieYinStatus(param1:ByteArray) : void
      {
         var stage:int = 0;
         var count:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            stage = bytes.readInt();
            count = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onJieYin_updateStatus(stage,count);
         }
      }
      
      public function requestJieYin_eatUpAutoConsumeAllZq() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(1);
         sendPacket(SendOpCodes.JIE_YIN,_loc1_);
      }
      
      public function action_JieYinEatUpResult(param1:ByteArray) : void
      {
         var result:int = 0;
         var addCount:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            result = bytes.readInt();
            addCount = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onJieYin_eatUpResult(result,addCount);
         }
      }
   }
}

