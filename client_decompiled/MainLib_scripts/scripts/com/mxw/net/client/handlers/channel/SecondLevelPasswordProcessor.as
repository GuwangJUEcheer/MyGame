package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class SecondLevelPasswordProcessor extends AbstractProcessor
   {
      
      public function SecondLevelPasswordProcessor()
      {
         super();
      }
      
      public function addPasswordFirstTime(param1:String, param2:String) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(1);
         _loc3_.writeUTF(param1);
         _loc3_.writeUTF(param2);
         sendPacket(SendOpCodes.SECOND_LEVEL_PASSWORD,_loc3_);
      }
      
      public function sendQuestionsAndAnswers(param1:String, param2:String, param3:String, param4:String) : void
      {
         var _loc5_:ByteArray = PacketCreator.getEmptyPacket();
         _loc5_.writeByte(3);
         _loc5_.writeUTF(param1);
         _loc5_.writeUTF(param2);
         _loc5_.writeUTF(param3);
         _loc5_.writeUTF(param4);
         sendPacket(SendOpCodes.SECOND_LEVEL_PASSWORD,_loc5_);
      }
      
      public function requestModifyPassword() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(9);
         sendPacket(SendOpCodes.SECOND_LEVEL_PASSWORD,_loc1_);
      }
      
      public function sendContactInfo(param1:String, param2:String, param3:String) : void
      {
         var _loc4_:ByteArray = PacketCreator.getEmptyPacket();
         _loc4_.writeByte(2);
         _loc4_.writeUTF(param1);
         _loc4_.writeUTF(param2);
         _loc4_.writeUTF(param3);
         sendPacket(SendOpCodes.SECOND_LEVEL_PASSWORD,_loc4_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.SECOND_LEVEL_PASSWORD,this.handleAction)];
      }
      
      private function action_requestPassword(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         try
         {
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSecondLevelPassword_requestPassword();
         }
      }
      
      private function action_QAConformResult(param1:ByteArray) : void
      {
         var result:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            result = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSecondLevelPassword_QAConformResult(result);
         }
      }
      
      private function action_passwordResultFirstTime(param1:ByteArray) : void
      {
         var result:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            result = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSecondLevelPassword_passwordReusltFirstTime(result);
         }
      }
      
      public function conformDeletePassword(param1:String, param2:String, param3:String, param4:String) : void
      {
         var _loc5_:ByteArray = PacketCreator.getEmptyPacket();
         _loc5_.writeByte(6);
         _loc5_.writeUTF(param1);
         _loc5_.writeUTF(param2);
         _loc5_.writeUTF(param3);
         _loc5_.writeUTF(param4);
         sendPacket(SendOpCodes.SECOND_LEVEL_PASSWORD,_loc5_);
      }
      
      public function modifyPassword(param1:String, param2:String, param3:String) : void
      {
         var _loc4_:ByteArray = PacketCreator.getEmptyPacket();
         _loc4_.writeByte(7);
         _loc4_.writeUTF(param1);
         _loc4_.writeUTF(param2);
         _loc4_.writeUTF(param3);
         sendPacket(SendOpCodes.SECOND_LEVEL_PASSWORD,_loc4_);
      }
      
      public function sendConformQA(param1:String, param2:String, param3:String, param4:String) : void
      {
         var _loc5_:ByteArray = PacketCreator.getEmptyPacket();
         _loc5_.writeByte(4);
         _loc5_.writeUTF(param1);
         _loc5_.writeUTF(param2);
         _loc5_.writeUTF(param3);
         _loc5_.writeUTF(param4);
         sendPacket(SendOpCodes.SECOND_LEVEL_PASSWORD,_loc5_);
      }
      
      private function action_QAConformResultForDelete(param1:ByteArray) : void
      {
         var result:int = 0;
         var remainCount:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            result = bytes.readInt();
            remainCount = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSecondLevelPassword_QAConformResultForDelete(result,remainCount);
         }
      }
      
      public function releaseLock(param1:String) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(8);
         _loc2_.writeUTF(param1);
         sendPacket(SendOpCodes.SECOND_LEVEL_PASSWORD,_loc2_);
      }
      
      private function action_contactResult(param1:ByteArray) : void
      {
         var result:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            result = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSecondLevelPassword_contactResult(result);
         }
      }
      
      public function queryFirstTime() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.SECOND_LEVEL_PASSWORD,_loc1_);
      }
      
      private function action_QAResult(param1:ByteArray) : void
      {
         var result:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            result = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSecondLevelPassword_QAResult(result);
         }
      }
      
      private function action_requestModifyPasswordResult(param1:ByteArray) : void
      {
         var remainCount:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            remainCount = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSecondLevelPassword_requestModifyPasswordResult(remainCount);
         }
      }
      
      private function action_releaseLockResult(param1:ByteArray) : void
      {
         var result:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            result = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSecondLevelPassword_releaseLockResult(result);
         }
      }
      
      private function action_modifyPasswordResult(param1:ByteArray) : void
      {
         var result:int = 0;
         var remainCount:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            result = bytes.readInt();
            remainCount = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSecondLevelPassword_modifyPasswordResult(result,remainCount);
         }
      }
      
      public function requestDeletePassword() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(5);
         sendPacket(SendOpCodes.SECOND_LEVEL_PASSWORD,_loc1_);
      }
      
      private function action_Questions(param1:ByteArray) : void
      {
         var question1:String = null;
         var question2:String = null;
         var remainCount:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            question1 = bytes.readUTF();
            question2 = bytes.readUTF();
            remainCount = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSecondLevelPassword_Questions(question1,question2,remainCount);
         }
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
               this.action_passwordResultFirstTime(bytes);
               break;
            case 1:
               this.action_QAResult(bytes);
               break;
            case 2:
               this.action_isFirstTimeResult(bytes);
               break;
            case 3:
               this.action_contactResult(bytes);
               break;
            case 4:
               this.action_QAConformResult(bytes);
               break;
            case 5:
               this.action_Questions(bytes);
               break;
            case 6:
               this.action_modifyPasswordResult(bytes);
               break;
            case 7:
               this.action_requestPassword(bytes);
               break;
            case 8:
               this.action_releaseLockResult(bytes);
               break;
            case 9:
               this.action_QAConformResultForDelete(bytes);
               break;
            case 10:
               this.action_requestModifyPasswordResult(bytes);
         }
      }
      
      private function action_isFirstTimeResult(param1:ByteArray) : void
      {
         var result:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            result = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSecondLevelPassword_isFirstTimeResult(result);
         }
      }
   }
}

