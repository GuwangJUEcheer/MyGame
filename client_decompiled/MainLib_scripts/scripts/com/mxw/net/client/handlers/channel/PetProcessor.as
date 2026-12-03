package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.CocoPet;
   import com.mxw.data.movement.MovementList;
   import com.mxw.data.pet.MovePetInfo;
   import com.mxw.data.pet.PetChatInfo;
   import com.mxw.data.pet.PetSpawnInfo;
   import com.mxw.data.pet.PetStatItemList;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.geom.Point;
   import flash.utils.ByteArray;
   
   public final class PetProcessor extends AbstractProcessor
   {
      
      public function PetProcessor()
      {
         super();
      }
      
      public function requestPetMove(param1:Number, param2:Point, param3:MovementList) : void
      {
         var _loc4_:ByteArray = PacketCreator.getEmptyPacket();
         _loc4_.writeInt(9);
         _loc4_.writeDouble(param1);
         _loc4_.writeShort(param2.x);
         _loc4_.writeShort(param2.y);
         param3.encode(_loc4_);
         sendPacket(SendOpCodes.PET_ACTION,_loc4_);
      }
      
      public function requestPetRewash(param1:Number, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(6);
         _loc3_.writeDouble(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.PET_ACTION,_loc3_);
      }
      
      private function handlePetAction_updateSkillList(param1:ByteArray) : void
      {
         var skillNum:int = 0;
         var i:int = 0;
         var skill:SkillInfo = null;
         var bytes:ByteArray = param1;
         var cid:int = 0;
         var petUid:Number = 0;
         var skills:Array = new Array();
         try
         {
            cid = bytes.readInt();
            petUid = bytes.readDouble();
            skillNum = bytes.readInt();
            i = 0;
            while(i < skillNum)
            {
               skill = new SkillInfo();
               skill.decode(bytes);
               skills.push(skill);
               i++;
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onPetUpdateAllSkills(cid,petUid,skills);
         }
      }
      
      private function handlePetAction_updateStats(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var cid:int = 0;
         var uniqueid:Number = 0;
         var petStats:PetStatItemList = new PetStatItemList();
         try
         {
            cid = bytes.readInt();
            uniqueid = bytes.readDouble();
            petStats.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onPetUpdateStats(cid,uniqueid,petStats);
         }
      }
      
      public function requestExtendPetLimit(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeInt(19);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.PET_ACTION,_loc2_);
      }
      
      private function handlePetAction_updateName(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var cid:int = 0;
         var uniqueid:Number = 0;
         var name:String = null;
         try
         {
            cid = bytes.readInt();
            uniqueid = bytes.readDouble();
            name = bytes.readUTF();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onPetUpdateName(cid,uniqueid,name);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.PET_ACTION,this.handlePetAction)];
      }
      
      public function requestPetChat(param1:Number, param2:int, param3:String) : void
      {
         var _loc4_:ByteArray = PacketCreator.getEmptyPacket();
         _loc4_.writeInt(12);
         _loc4_.writeDouble(param1);
         _loc4_.writeShort(param2);
         _loc4_.writeUTF(param3);
         sendPacket(SendOpCodes.PET_ACTION,_loc4_);
      }
      
      public function requestPetChangeName(param1:Number, param2:String) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(3);
         _loc3_.writeDouble(param1);
         _loc3_.writeUTF(param2);
         sendPacket(SendOpCodes.PET_ACTION,_loc3_);
      }
      
      public function requestPetPickUp(param1:Number, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(11);
         _loc3_.writeDouble(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.PET_ACTION,_loc3_);
      }
      
      private function handlePetAction_levelup(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var cid:int = 0;
         var uniqueid:Number = 0;
         try
         {
            cid = bytes.readInt();
            uniqueid = bytes.readDouble();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onPetLevelUp(cid,uniqueid);
         }
      }
      
      public function requestPetFeed(param1:Number, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(4);
         _loc3_.writeDouble(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.PET_ACTION,_loc3_);
      }
      
      private function handlePetAction_show(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var petSpawn:PetSpawnInfo = new PetSpawnInfo();
         try
         {
            petSpawn.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onSpawnPet(petSpawn);
         }
      }
      
      public function requestPetEffect(param1:Number, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(20);
         _loc3_.writeDouble(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.PET_ACTION,_loc3_);
      }
      
      public function requestCatchPet(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeInt(21);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.PET_ACTION,_loc2_);
      }
      
      public function requestStrengthPotential(param1:Number, param2:int, param3:int) : void
      {
         var _loc4_:ByteArray = PacketCreator.getEmptyPacket();
         _loc4_.writeInt(18);
         _loc4_.writeDouble(param1);
         _loc4_.writeInt(param2);
         _loc4_.writeInt(param3);
         sendPacket(SendOpCodes.PET_ACTION,_loc4_);
      }
      
      private function handlePetAction_updateZhufuState(param1:ByteArray) : void
      {
         var itemid:int = 0;
         var remainingSec:int = 0;
         var totalSec:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            itemid = bytes.readInt();
            remainingSec = bytes.readInt();
            totalSec = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onPetUpdateZhufuState(itemid,remainingSec,totalSec);
         }
      }
      
      public function requestAttackOut(param1:Number) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeInt(13);
         _loc2_.writeDouble(param1);
         sendPacket(SendOpCodes.PET_ACTION,_loc2_);
      }
      
      private function handlePetAction_updateSkill(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var cid:int = 0;
         var uniqueid:Number = 0;
         var skillid:int = 0;
         var skilllevel:int = 0;
         var masterlevel:int = 0;
         try
         {
            cid = bytes.readInt();
            uniqueid = bytes.readDouble();
            skillid = bytes.readInt();
            skilllevel = bytes.readInt();
            masterlevel = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onPetUpdateSkill(cid,uniqueid,skillid,skilllevel,masterlevel);
         }
      }
      
      private function handlePetAction_update(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var pet:CocoPet = new CocoPet();
         try
         {
            pet.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onPetUpdate(pet);
         }
      }
      
      public function requestRongHun(param1:Number, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(22);
         _loc3_.writeDouble(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.PET_ACTION,_loc3_);
      }
      
      public function requestPetLearnSkill(param1:Number, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(8);
         _loc3_.writeDouble(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.PET_ACTION,_loc3_);
      }
      
      public function requestTakeOffEquip(param1:Number, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(16);
         _loc3_.writeDouble(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.PET_ACTION,_loc3_);
      }
      
      private function handlePetAction_iniList(param1:ByteArray) : void
      {
         var petNum:int = 0;
         var pet:CocoPet = null;
         var bytes:ByteArray = param1;
         var petLimit:int = 0;
         var petList:Array = new Array();
         var i:int = 0;
         try
         {
            petLimit = bytes.readInt();
            petNum = bytes.readInt();
            i = 0;
            while(i < petNum)
            {
               pet = new CocoPet();
               pet.decode(bytes);
               petList.push(pet);
               i++;
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onPetIniList(petLimit,petList);
         }
      }
      
      private function handlePetAction_move(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var moveInfo:MovePetInfo = new MovePetInfo();
         try
         {
            moveInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onMovePet(moveInfo);
         }
      }
      
      private function handlePetAction_updateEquip(param1:ByteArray) : void
      {
         var type:int = 0;
         var bytes:ByteArray = param1;
         var cid:int = 0;
         var uniqueid:Number = 0;
         var equip:CocoEquip = new CocoEquip();
         try
         {
            cid = bytes.readInt();
            uniqueid = bytes.readDouble();
            type = bytes.readByte();
            equip.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onPetUpdateEquip(cid,uniqueid,equip);
         }
      }
      
      public function requestCallOutPet(param1:Number) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeInt(1);
         _loc2_.writeDouble(param1);
         sendPacket(SendOpCodes.PET_ACTION,_loc2_);
      }
      
      public function requestPetRelease(param1:Number) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeInt(5);
         _loc2_.writeDouble(param1);
         sendPacket(SendOpCodes.PET_ACTION,_loc2_);
      }
      
      public function requestEvolutionUp(param1:Number, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(17);
         _loc3_.writeDouble(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.PET_ACTION,_loc3_);
      }
      
      private function handlePetAction_unshow(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var cid:int = 0;
         var uniqueid:Number = 0;
         var newSlot:int = 0;
         try
         {
            cid = bytes.readInt();
            uniqueid = bytes.readDouble();
            newSlot = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onRemovePet(cid,uniqueid,newSlot);
         }
      }
      
      private function handlePetAction_chat(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var petChar:PetChatInfo = new PetChatInfo();
         try
         {
            petChar.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onPetChat(petChar);
         }
      }
      
      public function requestPetChangeSavvy(param1:Number, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(7);
         _loc3_.writeDouble(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.PET_ACTION,_loc3_);
      }
      
      protected function handlePetAction(param1:ByteArray) : void
      {
         var _loc2_:int = param1.readByte();
         switch(_loc2_)
         {
            case 0:
               this.handlePetAction_iniList(param1);
               break;
            case 1:
               this.handlepetAction_create(param1);
               break;
            case 2:
               this.handlePetAction_update(param1);
               break;
            case 3:
               this.handlePetAction_delete(param1);
               break;
            case 4:
               this.handlePetAction_show(param1);
               break;
            case 5:
               this.handlePetAction_attach(param1);
               break;
            case 6:
               this.handlePetAction_unshow(param1);
               break;
            case 7:
               this.handlePetAction_move(param1);
               break;
            case 8:
               this.handlePetAction_levelup(param1);
               break;
            case 9:
               this.handlePetAction_chat(param1);
               break;
            case 10:
               this.handlePetAction_updateStats(param1);
               break;
            case 11:
               this.handlePetAction_updateName(param1);
               break;
            case 12:
               this.handlePetAction_updateSkill(param1);
               break;
            case 13:
               this.handlePetAction_updateEquip(param1);
               break;
            case 14:
               this.handlePetAction_removeEquip(param1);
               break;
            case 15:
               this.handlePetAction_evolutionUp(param1);
               break;
            case 16:
               this.handlePetAction_effect(param1);
               break;
            case 17:
               this.handlePetAction_updateSkillList(param1);
               break;
            case 18:
               this.handlePetAction_updateZhufuState(param1);
               break;
            case 19:
               this.handlePetAction_evolutionResult(param1);
         }
      }
      
      private function handlepetAction_create(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var pet:CocoPet = new CocoPet();
         try
         {
            pet.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onPetCreate(pet);
         }
      }
      
      private function handlePetAction_attach(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var petSpawn:PetSpawnInfo = new PetSpawnInfo();
         try
         {
            petSpawn.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onAttachPet(petSpawn);
         }
      }
      
      public function requestPutOnEquip(param1:Number, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(15);
         _loc3_.writeDouble(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.PET_ACTION,_loc3_);
      }
      
      public function requestCallBackPet(param1:Number) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeInt(2);
         _loc2_.writeDouble(param1);
         sendPacket(SendOpCodes.PET_ACTION,_loc2_);
      }
      
      public function requestCreatePet(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeInt(0);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.PET_ACTION,_loc2_);
      }
      
      private function handlePetAction_evolutionResult(param1:ByteArray) : void
      {
         var charId:int = 0;
         var petUid:Number = NaN;
         var result:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            charId = bytes.readInt();
            petUid = bytes.readDouble();
            result = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onPetEvolutionResult(charId,petUid,result);
         }
      }
      
      public function requestPetAutoPot(param1:Number, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(10);
         _loc3_.writeDouble(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.PET_ACTION,_loc3_);
      }
      
      private function handlePetAction_removeEquip(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var cid:int = 0;
         var uniqueid:Number = 0;
         var slot:int = 0;
         try
         {
            cid = bytes.readInt();
            uniqueid = bytes.readDouble();
            slot = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onPetRemoveEquip(cid,uniqueid,slot);
         }
      }
      
      private function handlePetAction_effect(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var petUid:Number = 0;
         var effect:int = 0;
         try
         {
            petUid = bytes.readDouble();
            effect = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onPetEffect(petUid,effect);
         }
      }
      
      private function handlePetAction_evolutionUp(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var pet:CocoPet = new CocoPet();
         try
         {
            pet.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onPetEvulutionUp(pet);
         }
      }
      
      private function handlePetAction_delete(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var uniqueid:Number = 0;
         try
         {
            uniqueid = bytes.readDouble();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onPetDelete(uniqueid);
         }
      }
      
      public function requestAttackBack(param1:Number) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeInt(14);
         _loc2_.writeDouble(param1);
         sendPacket(SendOpCodes.PET_ACTION,_loc2_);
      }
   }
}

