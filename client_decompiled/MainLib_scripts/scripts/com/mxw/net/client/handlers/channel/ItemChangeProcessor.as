package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.equip.EquipInlayInfo;
   import com.mxw.data.equip.EquipPlusInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class ItemChangeProcessor extends AbstractProcessor
   {
      
      public function ItemChangeProcessor()
      {
         super();
      }
      
      private function handleHuiZhangStoneMergerResponse(param1:ByteArray) : void
      {
         var succCnt:int = 0;
         var succStoneId:int = 0;
         var leftCnt:int = 0;
         var leftStoneId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            succCnt = bytes.readInt();
            succStoneId = bytes.readInt();
            leftCnt = bytes.readInt();
            leftStoneId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onHuiZhangStoneMergeResponse(succCnt,succStoneId,leftCnt,leftStoneId);
         }
      }
      
      public function requestMergeJade(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(10);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc2_);
      }
      
      public function handleStoneMergeResponse(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var succCnt:int = 0;
         var succStoneId:int = 0;
         var succStoneLevel:int = 0;
         var failCnt:int = 0;
         var failStoneId:int = 0;
         var failStoneLevel:int = 0;
         var leftCnt:int = 0;
         var leftStoneId:int = 0;
         var leftStoneLevel:int = 0;
         try
         {
            succCnt = bytes.readInt();
            succStoneId = bytes.readInt();
            succStoneLevel = bytes.readInt();
            failCnt = bytes.readInt();
            failStoneId = bytes.readInt();
            failStoneLevel = bytes.readInt();
            leftCnt = bytes.readInt();
            leftStoneId = bytes.readInt();
            leftStoneLevel = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onStoneMergeResponse(succCnt,succStoneId,succStoneLevel,failCnt,failStoneId,failStoneLevel,leftCnt,leftStoneId,leftStoneLevel);
         }
      }
      
      public function requestForgeAdditive(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(22);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc2_);
      }
      
      public function requestStageUp120(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(28);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc3_);
      }
      
      public function requestTransformCardSwap(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(29);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc3_);
      }
      
      public function requestTransformCardSpecialSwap(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(39);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc3_);
      }
      
      public function requestEquipJobConvert(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(34);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc2_);
      }
      
      public function requestWashSpecialAttr(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(32);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc2_);
      }
      
      public function requestSelectSpecialAttr(param1:int, param2:Boolean) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(33);
         _loc3_.writeInt(param1);
         _loc3_.writeByte(param2 ? 1 : 0);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc3_);
      }
      
      public function requestWashMythAttr(param1:int, param2:int = 1) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(35);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc3_);
      }
      
      public function requestSelectMythAttr(param1:int, param2:Boolean) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(36);
         _loc3_.writeInt(param1);
         _loc3_.writeByte(param2 ? 1 : 0);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc3_);
      }
      
      public function requestResetMythWuxing(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(37);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc2_);
      }
      
      public function requestResetMythForge(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(38);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc2_);
      }
      
      public function requestChangeTaleAttribute(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(24);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc2_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.STONE_MERGE_RESPONSE,this.handleStoneMergeResponse),new RegisterInfo(ReceiveOpCodes.EQUIP_INLAY_INFO,this.handleEquipInlayInfo),new RegisterInfo(ReceiveOpCodes.WASH_PLUS_VALUE_RES,this.handleEquipWashPlusValueResponse),new RegisterInfo(ReceiveOpCodes.WASH_SPECIAL_ATTR_RES,this.handleEquipWashSpecialAttrResponse),new RegisterInfo(ReceiveOpCodes.WASH_MYTH_ATTR_RES,this.handleEquipWashMythAttrResponse),new RegisterInfo(ReceiveOpCodes.EQUIP_FORGESTRENGTH_RESULT,this.handleEquipForgeStrengthResponse),new RegisterInfo(ReceiveOpCodes.EQUIP_FORGEADDITIVE_RESULT,this.handleEquipForgeAdditiveResponse),new RegisterInfo(ReceiveOpCodes.EQUIP_KUNCHONG_STRENGTH_RESULT,this.handleKunChongStrengthResponse),new RegisterInfo(ReceiveOpCodes.HUI_ZHANG_STONE_MERGE_RES,this.handleHuiZhangStoneMergerResponse)];
      }
      
      public function requestChangeToOrange(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(23);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc2_);
      }
      
      public function requestWashPlusValue(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(18);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc3_);
      }
      
      public function requestSelectPlusValue(param1:int, param2:Boolean) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(19);
         _loc3_.writeInt(param1);
         _loc3_.writeByte(param2 ? 1 : 0);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc3_);
      }
      
      public function requestStrengthKunChong(param1:int, param2:Boolean, param3:int) : void
      {
         var _loc4_:int = param2 ? 1 : 0;
         var _loc5_:ByteArray = PacketCreator.getEmptyPacket();
         _loc5_.writeByte(25);
         _loc5_.writeInt(param1);
         _loc5_.writeInt(_loc4_);
         _loc5_.writeInt(param3);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc5_);
      }
      
      public function requestInlay(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(1);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc3_);
      }
      
      public function requestMergeHuiZhangStone(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(26);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc2_);
      }
      
      public function requestRepairEquip(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(7);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc2_);
      }
      
      public function requestUninlay(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(2);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc3_);
      }
      
      public function handleKunChongStrengthResponse(param1:ByteArray) : void
      {
         var equipSlot:int = 0;
         var result:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            equipSlot = bytes.readInt();
            result = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onKunChongStrength(equipSlot,result);
         }
      }
      
      public function requestFullPlusValue(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:ByteArray = PacketCreator.getEmptyPacket();
         _loc4_.writeByte(20);
         _loc4_.writeInt(param1);
         _loc4_.writeInt(param2);
         _loc4_.writeInt(param3);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc4_);
      }
      
      public function requestStageUpHuiZhang(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(27);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc2_);
      }
      
      public function requestRecoverEquip(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(8);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc2_);
      }
      
      public function requestBindItem(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(9);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc2_);
      }
      
      public function requestResetStrength(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(6);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc3_);
      }
      
      public function requestChangeAptitude(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(4);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc3_);
      }
      
      public function handleEquipForgeStrengthResponse(param1:ByteArray) : void
      {
         var equipSlot:int = 0;
         var result:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            equipSlot = bytes.readInt();
            result = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onForgeStrength(equipSlot,result);
         }
      }
      
      public function requestStageUp(param1:int, param2:int, param3:Boolean, param4:Boolean) : void
      {
         var _loc5_:ByteArray = PacketCreator.getEmptyPacket();
         _loc5_.writeByte(3);
         _loc5_.writeInt(param1);
         _loc5_.writeInt(param2);
         _loc5_.writeByte(param3 == true ? 1 : 0);
         _loc5_.writeByte(param4 == true ? 1 : 0);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc5_);
      }
      
      public function handleEquipInlayInfo(param1:ByteArray) : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:EquipInlayInfo = null;
         var _loc2_:int = 0;
         var _loc3_:Array = new Array();
         if(channelListener)
         {
            _loc2_ = param1.readInt();
            _loc4_ = param1.readInt();
            _loc5_ = 0;
            while(_loc5_ < _loc4_)
            {
               _loc6_ = new EquipInlayInfo();
               _loc6_.stoneId = param1.readInt();
               _loc6_.stoneLevel = param1.readInt();
               _loc6_.attrType = param1.readInt();
               _loc6_.skillId = param1.readInt();
               _loc6_.attrValue = param1.readInt();
               _loc3_.push(_loc6_);
               _loc5_++;
            }
            channelListener.onEquipInlayInfo(_loc2_,_loc3_);
         }
      }
      
      public function requestSpecialStageUp(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(12);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc2_);
      }
      
      public function requestStrength(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(5);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc3_);
      }
      
      public function handleEquipWashPlusValueResponse(param1:ByteArray) : void
      {
         var equipSlot:int = 0;
         var result:int = 0;
         var plusList:Array = null;
         var cnt:int = 0;
         var i:int = 0;
         var plus:EquipPlusInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            equipSlot = bytes.readInt();
            result = bytes.readInt();
            plusList = new Array();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               plus = new EquipPlusInfo();
               plus.subAttrType = bytes.readInt();
               plus.subArrtValue = bytes.readInt();
               plusList.push(plus);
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
            channelListener.onEquipWashPlusValueResponse(equipSlot,result,plusList);
         }
      }
      
      public function handleEquipWashSpecialAttrResponse(param1:ByteArray) : void
      {
         var equipSlot:int = 0;
         var result:int = 0;
         var specialList:Array = null;
         var cnt:int = 0;
         var i:int = 0;
         var plus:EquipPlusInfo = null;
         var specialLevel:int = 0;
         var specialEffectType:int = 0;
         var afterimageFlag:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            equipSlot = bytes.readInt();
            result = bytes.readInt();
            specialList = new Array();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               plus = new EquipPlusInfo();
               plus.subAttrType = bytes.readInt();
               plus.subArrtValue = bytes.readInt();
               specialList.push(plus);
               i++;
            }
            specialLevel = bytes.readInt();
            specialEffectType = bytes.readInt();
            afterimageFlag = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onEquipWashSpecialAttrResponse(equipSlot,result,specialList,specialLevel,specialEffectType,afterimageFlag);
         }
      }
      
      public function handleEquipWashMythAttrResponse(param1:ByteArray) : void
      {
         var equipSlot:int = 0;
         var result:int = 0;
         var mythList:Array = null;
         var cnt:int = 0;
         var i:int = 0;
         var plus:EquipPlusInfo = null;
         var forgeCount:int = 0;
         var forgeType:int = 0;
         var mythSkillId:int = 0;
         var mythSkillLevel:int = 0;
         var mythWuxing:int = 0;
         var mythWuxingLevel:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            equipSlot = bytes.readInt();
            result = bytes.readInt();
            mythList = new Array();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               plus = new EquipPlusInfo();
               plus.subAttrType = bytes.readInt();
               plus.subArrtValue = bytes.readInt();
               mythList.push(plus);
               i++;
            }
            if(bytes.bytesAvailable >= 24)
            {
               forgeCount = bytes.readInt();
               forgeType = bytes.readInt();
               mythSkillId = bytes.readInt();
               mythSkillLevel = bytes.readInt();
               mythWuxing = bytes.readInt();
               mythWuxingLevel = bytes.readInt();
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onEquipWashMythAttrResponse(equipSlot,result,mythList,forgeCount,forgeType,mythSkillId,mythSkillLevel,mythWuxing);
         }
      }
      
      public function requestKeYing(param1:int, param2:Boolean) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(16);
         _loc3_.writeInt(param1);
         _loc3_.writeByte(param2 ? 1 : 0);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc3_);
      }
      
      public function requestWashBorn(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(15);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc2_);
      }
      
      public function requestJadeInlay(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(13);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc3_);
      }
      
      public function requestForgeStrength(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(21);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc2_);
      }
      
      public function handleEquipForgeAdditiveResponse(param1:ByteArray) : void
      {
         var equipSlot:int = 0;
         var result:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            equipSlot = bytes.readInt();
            result = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onForgeAdditive(equipSlot,result);
         }
      }
      
      public function requestMergeStone(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         var _loc3_:int = 0;
         _loc2_.writeByte(0);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc2_);
      }
      
      public function requestMergeStoneLucky(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(31);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc3_);
      }
      
      public function requestAddPlusCnt(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(17);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc3_);
      }
      
      public function requestChangeJade(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(11);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc2_);
      }
      
      public function requestJadeUninlay(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(14);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.ITEM_CHANGE,_loc3_);
      }
   }
}

