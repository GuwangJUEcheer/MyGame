package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import flash.utils.ByteArray;
   
   public class SkillChangeProcessor extends AbstractProcessor
   {
      
      public function SkillChangeProcessor()
      {
         super();
      }
      
      public function requestLearnSkill(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(0);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.SKILL_CHANGE,_loc2_);
      }
      
      public function requestSkillLevelUp(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(2);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.SKILL_CHANGE,_loc2_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [];
      }
   }
}

