package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.CharApInfo;
   import com.mxw.data.CharacterFullInfo;
   import com.mxw.data.mai.MaiStatistic;
   import com.mxw.data.marry.MarryHongBaoInfo;
   import com.mxw.data.marry.MarryListInfo;
   import com.mxw.data.marry.MarryTableInfo;
   import com.mxw.data.skill.SkillInfoList;
   import com.mxw.data.utils.DataUtil;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class FriendProcessor extends AbstractProcessor
   {
      
      public function FriendProcessor()
      {
         super();
      }
      
      public function requestFindEnemy(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(10);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.FRIENDLIST,_loc2_);
      }
      
      public function requestAcceptTa(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(21);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.FRIENDLIST,_loc3_);
      }
      
      public function requestUnbanFriend(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(6);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.FRIENDLIST,_loc2_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.FRIENDLIST,this.handleFriendListPacket)];
      }
      
      public function requestSendMsg(param1:String, param2:*) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(28);
         _loc3_.writeUTF(param1);
         DataUtil.writeObjectAsBuffer(_loc3_,param2);
         sendPacket(SendOpCodes.FRIENDLIST,_loc3_);
      }
      
      public function requestSongHongBao(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:ByteArray = PacketCreator.getEmptyPacket();
         _loc4_.writeByte(37);
         _loc4_.writeInt(param1);
         _loc4_.writeInt(param2);
         _loc4_.writeInt(param3);
         sendPacket(SendOpCodes.FRIENDLIST,_loc4_);
      }
      
      public function requestDeleteMsg(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(29);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.FRIENDLIST,_loc2_);
      }
      
      public function requestAddFriend(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.FRIENDLIST,_loc2_);
      }
      
      public function requestCanJiaMarryTable(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:int = param2 + 10000;
         var _loc5_:ByteArray = PacketCreator.getEmptyPacket();
         _loc5_.writeByte(35);
         _loc5_.writeInt(param1);
         _loc5_.writeInt(_loc4_);
         _loc5_.writeInt(param3);
         sendPacket(SendOpCodes.FRIENDLIST,_loc5_);
      }
      
      public function requestEatMarryTable(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:int = param2 + 10000;
         var _loc5_:ByteArray = PacketCreator.getEmptyPacket();
         _loc5_.writeByte(38);
         _loc5_.writeInt(param1);
         _loc5_.writeInt(_loc4_);
         _loc5_.writeInt(param3);
         sendPacket(SendOpCodes.FRIENDLIST,_loc5_);
      }
      
      protected function handleFriendListPacket(param1:ByteArray) : void
      {
         var action:int = 0;
         var params:Object = null;
         var charInfo:CharacterFullInfo = null;
         var apInfo:CharApInfo = null;
         var maiStatistic:MaiStatistic = null;
         var maiValid:Boolean = false;
         var taLevel:int = 0;
         var skillInfoList:SkillInfoList = null;
         var skillValid:Boolean = false;
         var arr:Array = null;
         var len:int = 0;
         var i:uint = 0;
         var info:MarryListInfo = null;
         var renCi:int = 0;
         var shouYi:int = 0;
         var shengYu:int = 0;
         var hbList:Array = null;
         var hbLen:int = 0;
         var hbInfo:MarryHongBaoInfo = null;
         var renShu:int = 0;
         var exp:int = 0;
         var zq:int = 0;
         var tbList:Array = null;
         var tbLen:int = 0;
         var tableInfo:MarryTableInfo = null;
         var mMoney:int = 0;
         var hbCnt:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            action = bytes.readByte();
            if(action < 38)
            {
               if(action != 16 && action != 36 && action != 37)
               {
                  params = DataUtil.readBufferAsObject(bytes);
               }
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
                  channelListener.onFriend_updateFriendInfo(params);
                  break;
               case 2:
                  channelListener.onFriend_updateFriendList(params);
                  break;
               case 3:
                  channelListener.onFriend_updateFriendEntry(params);
                  break;
               case 4:
                  channelListener.onFriend_removeFriendEntry(params);
                  break;
               case 5:
                  channelListener.onFriend_addFriendApply(params);
                  break;
               case 6:
                  channelListener.onFriend_acceptFriendApply(params);
                  break;
               case 7:
                  if(params.tag != null)
                  {
                     params.tag = DataUtil.readObjectFromBuffer(params.tag);
                  }
                  channelListener.onFriend_chatWithFriend(params);
                  break;
               case 8:
                  channelListener.onFriend_findEnemyResult(params);
                  break;
               case 13:
                  channelListener.onFriend_receiveTaWhenLogin(params);
                  break;
               case 14:
                  channelListener.onFriend_taStart(params);
                  break;
               case 15:
                  channelListener.onFriend_receiveChatList(params);
                  break;
               case 16:
                  try
                  {
                     charInfo = new CharacterFullInfo();
                     charInfo.decode(bytes);
                     apInfo = new CharApInfo();
                     apInfo.decode(bytes);
                  }
                  catch(e:Error)
                  {
                     break;
                  }
                  channelListener.onFriend_receiveTaInfo(charInfo,apInfo);
                  break;
               case 17:
                  channelListener.onFriend_receiveTaRequest(params);
                  break;
               case 18:
                  channelListener.onFriend_refuseTa(params);
                  break;
               case 19:
                  channelListener.onFriend_acceptTa(params);
                  break;
               case 20:
                  channelListener.onFriend_addTaSuccess(params);
                  break;
               case 21:
                  channelListener.onFriend_addTaFail(params);
                  break;
               case 23:
                  channelListener.onFriend_divorceSuccess(params);
                  break;
               case 24:
                  channelListener.onFriend_divorceFail(params);
                  break;
               case 25:
                  channelListener.onFriend_receiveTaMsg(params);
                  break;
               case 26:
                  channelListener.onFriend_sendMsgFail(params);
                  break;
               case 27:
                  channelListener.onFriend_sendMsgSuccess(params);
                  break;
               case 28:
                  channelListener.onFriend_sendDongSuccess(params);
                  break;
               case 29:
                  channelListener.onFriend_sendDongFail(params);
                  break;
               case 30:
                  channelListener.onFriend_receiveDong(params);
                  break;
               case 31:
                  channelListener.onFriend_requestTaFail(params);
                  break;
               case 32:
                  channelListener.onFriend_upgradeJade(params);
                  break;
               case 33:
                  channelListener.onFriend_deleteTaMsg(params);
                  break;
               case 34:
                  channelListener.onFriend_taErrMsg(params);
                  break;
               case 36:
                  try
                  {
                     maiStatistic = null;
                     maiValid = bytes.readBoolean();
                     if(maiValid)
                     {
                        maiStatistic = new MaiStatistic();
                        maiStatistic.decode(bytes);
                     }
                  }
                  catch(e:Error)
                  {
                     break;
                  }
                  channelListener.onFriend_receiveTaMai(maiStatistic);
                  break;
               case 37:
                  try
                  {
                     taLevel = 0;
                     skillInfoList = null;
                     skillValid = bytes.readBoolean();
                     if(skillValid)
                     {
                        taLevel = bytes.readInt();
                        skillInfoList = new SkillInfoList();
                        skillInfoList.decode(bytes);
                     }
                  }
                  catch(e:Error)
                  {
                     break;
                  }
                  channelListener.onFriend_receiveTaSkill(taLevel,skillInfoList);
                  break;
               case 38:
                  try
                  {
                     arr = [];
                     len = bytes.readInt();
                     i = 0;
                     while(i < len)
                     {
                        info = new MarryListInfo();
                        info.decode(bytes);
                        arr.push(info);
                        i++;
                     }
                  }
                  catch(e:Error)
                  {
                     break;
                  }
                  channelListener.onFriend_receiveMarryList(arr);
                  break;
               case 39:
                  try
                  {
                     renCi = bytes.readInt();
                     shouYi = bytes.readInt();
                     shengYu = bytes.readInt();
                     hbList = [];
                     hbLen = bytes.readInt();
                     i = 0;
                     while(i < hbLen)
                     {
                        hbInfo = new MarryHongBaoInfo();
                        hbInfo.decode(bytes);
                        hbList.push(hbInfo);
                        i++;
                     }
                  }
                  catch(e:Error)
                  {
                     break;
                  }
                  channelListener.onFriend_receiveLingQuHongBao(renCi,shouYi,shengYu,hbList);
                  break;
               case 40:
                  try
                  {
                     renShu = bytes.readInt();
                     exp = bytes.readInt();
                     zq = bytes.readInt();
                  }
                  catch(e:Error)
                  {
                     break;
                  }
                  channelListener.onFriend_receiveCanJiaMarryTable(renShu,exp,zq);
                  break;
               case 41:
                  try
                  {
                     tbList = [];
                     tbLen = bytes.readInt();
                     i = 0;
                     while(i < tbLen)
                     {
                        tableInfo = new MarryTableInfo();
                        tableInfo.decode(bytes);
                        tbList.push(tableInfo);
                        i++;
                     }
                  }
                  catch(e:Error)
                  {
                     break;
                  }
                  channelListener.onFriend_receiveAddMarryTable(tbList);
                  break;
               case 42:
                  try
                  {
                     mMoney = bytes.readInt();
                     hbCnt = bytes.readInt();
                  }
                  catch(e:Error)
                  {
                     break;
                  }
                  channelListener.onFriend_receiveHongBaoCount(hbCnt,mMoney);
                  break;
               case 43:
                  channelListener.onFriend_receiveMarryOver();
                  break;
               case 44:
                  params = DataUtil.readBufferAsObject(bytes);
                  channelListener.onFriend_receiveFlower(params);
            }
         }
      }
      
      public function requestMarryList() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(33);
         sendPacket(SendOpCodes.FRIENDLIST,_loc1_);
      }
      
      public function requestTaSkill() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(31);
         sendPacket(SendOpCodes.FRIENDLIST,_loc1_);
      }
      
      public function requestDivorce(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(23);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.FRIENDLIST,_loc2_);
      }
      
      public function requestRefuseTa(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(22);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.FRIENDLIST,_loc2_);
      }
      
      public function requestDeleteFriend(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(3);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.FRIENDLIST,_loc2_);
      }
      
      public function requestTaMai() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(30);
         sendPacket(SendOpCodes.FRIENDLIST,_loc1_);
      }
      
      public function requestDeleteRecent(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(7);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.FRIENDLIST,_loc2_);
      }
      
      public function requestDeleteEnemy(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(9);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.FRIENDLIST,_loc2_);
      }
      
      public function requestAddTa(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(20);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.FRIENDLIST,_loc3_);
      }
      
      public function requestDongta() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(24);
         sendPacket(SendOpCodes.FRIENDLIST,_loc1_);
      }
      
      public function requestSongHongBaoCount(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(36);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.FRIENDLIST,_loc3_);
      }
      
      public function requestUpgradeJade(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(27);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.FRIENDLIST,_loc2_);
      }
      
      public function requestTaStart(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(15);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.FRIENDLIST,_loc2_);
      }
      
      public function requestLingQuHongBao(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(34);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.FRIENDLIST,_loc2_);
      }
      
      public function requestGetHalfRing(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(14);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.FRIENDLIST,_loc2_);
      }
      
      public function requestChatWithFriend(param1:int, param2:String, param3:*) : void
      {
         var _loc4_:ByteArray = PacketCreator.getEmptyPacket();
         _loc4_.writeByte(8);
         _loc4_.writeInt(param1);
         _loc4_.writeUTF(param2);
         DataUtil.writeObjectAsBuffer(_loc4_,param3);
         sendPacket(SendOpCodes.FRIENDLIST,_loc4_);
      }
      
      public function requestJuBanMarry(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(32);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.FRIENDLIST,_loc3_);
      }
      
      public function requestTaInfo() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(16);
         sendPacket(SendOpCodes.FRIENDLIST,_loc1_);
      }
      
      public function requestSendFlower(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(39);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.FRIENDLIST,_loc3_);
      }
      
      public function requestAcceptFriend(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(2);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.FRIENDLIST,_loc2_);
      }
      
      public function requestBanFriend(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(4);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.FRIENDLIST,_loc2_);
      }
   }
}

