package com.mxw.data
{
   import com.mxw.data.item.ItemList;
   import com.mxw.data.quest.CompletedQuestList;
   import com.mxw.data.quest.StartedQuestList;
   import com.mxw.data.skill.SkillCooldownInfoList;
   import com.mxw.data.skill.SkillInfoList;
   import com.mxw.data.utils.StringCodec;
   import flash.utils.ByteArray;
   
   public class CharacterWarpInfo implements ISerializable
   {
      
      public var cocoNuts:Number;
      
      public var cash_bind:Number;
      
      public var commonSlots:int;
      
      public var name:String;
      
      public var disableHint:Boolean;
      
      public var shenqiItems:ItemList = new ItemList();
      
      public var isMergeWorld:Boolean;
      
      public var completedQuestList:CompletedQuestList = new CompletedQuestList();
      
      public var systemTime:int;
      
      public var skillInfoList:SkillInfoList = new SkillInfoList();
      
      public var startedQuestList:StartedQuestList = new StartedQuestList();
      
      public var buddyCapacity:int;
      
      public var cocoNutsBind:Number;
      
      public var stats:CharacterStats = new CharacterStats();
      
      public var skillCooldownInfoList:SkillCooldownInfoList = new SkillCooldownInfoList();
      
      public var storageSlotLimit:int;
      
      public var ringItems:ItemList = new ItemList();
      
      public var lingQiItems:ItemList = new ItemList();
      
      public var renJuItems:ItemList = new ItemList();
      
      public function CharacterWarpInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         if(this.stats == null)
         {
            this.stats = new CharacterStats();
         }
         this.stats.decode(param1);
         this.buddyCapacity = param1.readUnsignedByte();
         var _loc2_:StringCodec = new StringCodec();
         _loc2_.decode(param1);
         this.name = _loc2_.value;
         this.cocoNuts = param1.readDouble();
         this.cocoNutsBind = param1.readDouble();
         this.cash_bind = param1.readDouble();
         this.commonSlots = param1.readInt();
         this.shenqiItems.decode(param1);
         this.ringItems.decode(param1);
         this.lingQiItems.decode(param1);
         this.renJuItems.decode(param1);
         this.skillInfoList.decode(param1);
         this.skillCooldownInfoList.decode(param1);
         this.storageSlotLimit = param1.readByte();
         this.isMergeWorld = param1.readBoolean();
         this.disableHint = param1.readBoolean();
         this.systemTime = param1.readInt();
      }
   }
}

