package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.CharXieOnlineInfo;
   import com.mxw.data.CharacterFullInfo;
   import com.mxw.data.utils.DataUtil;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import com.mxw.uifl.utils.TraceUtil;
   import flash.utils.ByteArray;
   
   public class TutorProcessor extends AbstractProcessor
   {
      
      public function TutorProcessor()
      {
         super();
      }
      
      public function requestRefuseTutor(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(5);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.TUTOR,_loc2_);
      }
      
      public function requestAcceptStudent(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(8);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.TUTOR,_loc2_);
      }
      
      public function requestFetchFame() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(14);
         sendPacket(SendOpCodes.TUTOR,_loc1_);
      }
      
      public function requestFetchFameExp(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(13);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.TUTOR,_loc2_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.TUTOR,this.handleTutorListPacket)];
      }
      
      public function requestGiveItem() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(11);
         sendPacket(SendOpCodes.TUTOR,_loc1_);
      }
      
      public function requestBuyExp(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(16);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.TUTOR,_loc2_);
      }
      
      public function requestLeaveTutor() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(9);
         sendPacket(SendOpCodes.TUTOR,_loc1_);
      }
      
      public function requestAutoAcceptTutor(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(19);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.TUTOR,_loc2_);
      }
      
      public function requestQueryStudents() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(2);
         sendPacket(SendOpCodes.TUTOR,_loc1_);
      }
      
      public function requestFetchExp() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(15);
         sendPacket(SendOpCodes.TUTOR,_loc1_);
      }
      
      public function requestLeaveStudent(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(10);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.TUTOR,_loc2_);
      }
      
      protected function handleTutorListPacket(param1:ByteArray) : void
      {
         var action:int = 0;
         var params:Object = null;
         var charInfo:CharacterFullInfo = null;
         var xieOnlineInfo:CharXieOnlineInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            action = bytes.readByte();
            if(action != 20)
            {
               params = DataUtil.readBufferAsObject(bytes);
            }
         }
         catch(e:Error)
         {
         }
         if(channelListener)
         {
            switch(action)
            {
               case 1:
                  channelListener.onTutor_queryTutors(params);
                  break;
               case 2:
                  channelListener.onTutor_queryStudents(params);
                  break;
               case 3:
                  channelListener.onTutor_updateInfo(params);
                  break;
               case 4:
                  channelListener.onTutor_requestTutor(params);
                  break;
               case 5:
                  channelListener.onTutor_requestStudent(params);
                  break;
               case 6:
                  channelListener.onTutor_refuseTutor(params);
                  break;
               case 7:
                  channelListener.onTutor_refuseStudent(params);
                  break;
               case 8:
                  channelListener.onTutor_addTutor(params);
                  break;
               case 9:
                  channelListener.onTutor_addStudent(params);
                  break;
               case 10:
                  channelListener.onTutor_removeTutor(params);
                  break;
               case 11:
                  channelListener.onTutor_removeStudent(params);
                  break;
               case 12:
                  channelListener.onTutor_gainFameExp(params);
                  break;
               case 13:
                  channelListener.onTutor_gainItem(params);
                  break;
               case 14:
                  channelListener.onTutor_updateList(params);
                  break;
               case 15:
                  channelListener.onTutor_updateTutorDataSelf(params);
                  break;
               case 16:
                  channelListener.onTutor_updateTutorData(params);
                  break;
               case 17:
                  channelListener.onTutor_recommendedTutors(params);
                  break;
               case 18:
                  channelListener.onTutor_recommendedStudents(params);
                  break;
               case 19:
                  channelListener.onTutor_updateGainList(params);
                  break;
               case 20:
                  try
                  {
                     charInfo = new CharacterFullInfo();
                     charInfo.decode(bytes);
                     xieOnlineInfo = new CharXieOnlineInfo();
                     xieOnlineInfo.decode(bytes);
                  }
                  catch(e:Error)
                  {
                     TraceUtil.debugTrace(e);
                     break;
                  }
                  channelListener.onTutor_charInfo(charInfo,xieOnlineInfo);
            }
         }
      }
      
      public function requestCharInfo(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(17);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.TUTOR,_loc2_);
      }
      
      public function requestQueryTutors() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(1);
         sendPacket(SendOpCodes.TUTOR,_loc1_);
      }
      
      public function requestApplyTutor(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(3);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.TUTOR,_loc2_);
      }
      
      public function requestRefuseStudent(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(6);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.TUTOR,_loc2_);
      }
      
      public function requestAutoAcceptStudent(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(18);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.TUTOR,_loc2_);
      }
      
      public function requestApplyStudent(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(4);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.TUTOR,_loc2_);
      }
      
      public function requestFetchItem() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(12);
         sendPacket(SendOpCodes.TUTOR,_loc1_);
      }
      
      public function requestAcceptTutor(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(7);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.TUTOR,_loc2_);
      }
   }
}

