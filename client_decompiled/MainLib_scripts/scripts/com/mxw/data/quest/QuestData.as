package com.mxw.data.quest
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.enums.QuestStatus;
   import com.mxw.data.utils.ArrayCodec;
   import com.mxw.data.utils.Uint64;
   import flash.utils.ByteArray;
   
   public class QuestData implements ISerializable
   {
      
      public var itemIdCount:int;
      
      public var updateType:int;
      
      public var copyCompletes:Array;
      
      public var copyIdCount:int;
      
      public var questStatus:int;
      
      public var mobKills:MobKillInfoList = new MobKillInfoList();
      
      public var timestamp:Uint64;
      
      public var mobIdCount:int;
      
      public var questId:int;
      
      public var itemUses:Array;
      
      public function QuestData()
      {
         super();
         this.timestamp = null;
         this.mobIdCount = 0;
         this.mobKills = null;
         this.itemIdCount = 0;
         this.itemUses = null;
         this.copyIdCount = 0;
         this.copyCompletes = null;
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc2_:ArrayCodec = null;
         this.questId = param1.readInt();
         this.questStatus = param1.readUnsignedByte();
         if(QuestStatus.FORFEIT != this.questStatus)
         {
            if(QuestStatus.COMPLET == this.questStatus)
            {
               this.timestamp = new Uint64();
               this.timestamp.decode(param1);
            }
            else
            {
               if(QuestStatus.START != this.questStatus)
               {
                  throw new Error("unknown quest status");
               }
               this.updateType = param1.readByte();
               if(this.updateType == 1)
               {
                  this.mobKills = new MobKillInfoList();
                  this.mobKills.decode(param1);
                  this.mobIdCount = this.mobKills.length;
               }
               else if(this.updateType == 2)
               {
                  _loc2_ = new ArrayCodec(ItemUseInfo);
                  _loc2_.decode(param1);
                  this.itemUses = _loc2_.value;
                  this.itemIdCount = this.itemUses.length;
               }
               else if(this.updateType == 3)
               {
                  _loc2_ = new ArrayCodec(CopyCompleteInfo);
                  _loc2_.decode(param1);
                  this.copyCompletes = _loc2_.value;
                  this.copyIdCount = this.copyCompletes.length;
               }
            }
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

