package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class HuoyueduProcessor extends AbstractProcessor
   {
      
      public function HuoyueduProcessor()
      {
         super();
      }
      
      private function handleAction(param1:ByteArray) : void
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
               this.action_showPanel(bytes);
               break;
            case 1:
               this.action_updateGotLevel(bytes);
               break;
            case 2:
               this.action_updateOneEntry(bytes);
         }
      }
      
      public function requestGetGain() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(1);
         sendPacket(SendOpCodes.HUO_YUE,_loc1_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.HUO_YUE,this.handleAction)];
      }
      
      public function requestShowPanel() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.HUO_YUE,_loc1_);
      }
      
      private function action_updateGotLevel(param1:ByteArray) : void
      {
         var gotLevel:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            gotLevel = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onHuoyueduUpdateGotLevel(gotLevel);
         }
      }
      
      private function action_showPanel(param1:ByteArray) : void
      {
         var size:int = 0;
         var arr:Array = null;
         var i:int = 0;
         var gotLevel:int = 0;
         var totalHuoyuedu:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            size = bytes.readInt();
            arr = new Array();
            i = 0;
            while(i < size)
            {
               arr.push(bytes.readInt());
               i++;
            }
            gotLevel = bytes.readInt();
            totalHuoyuedu = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onHueyueduShowPanel(arr,gotLevel,totalHuoyuedu);
         }
      }
      
      private function action_updateOneEntry(param1:ByteArray) : void
      {
         var slot:int = 0;
         var added:int = 0;
         var addedHuoyuedu:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            slot = bytes.readInt();
            added = bytes.readInt();
            addedHuoyuedu = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.action_updateOneEntry(slot,added,addedHuoyuedu);
         }
      }
   }
}

