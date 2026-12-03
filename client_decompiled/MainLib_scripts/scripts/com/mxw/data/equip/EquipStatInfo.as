package com.mxw.data.equip
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class EquipStatInfo implements ISerializable
   {
      
      public var stoneid:int = 0;
      
      public var strengthLevel:int = 0;
      
      public var eqid:int = 0;
      
      public var strengthRatio:int = 0;
      
      public var strengthInfo:String = null;
      
      public var identifyInfo:String = null;
      
      public var isstrength:int = 0;
      
      public var isinlay:int = 0;
      
      public var isidentify:int = 0;
      
      public var stoneInfo:String = null;
      
      public var slot:int = 0;
      
      public function EquipStatInfo()
      {
         super();
      }
      
      public function clone() : EquipStatInfo
      {
         var _loc1_:EquipStatInfo = new EquipStatInfo();
         _loc1_.eqid = this.eqid;
         _loc1_.slot = this.slot;
         _loc1_.isidentify = this.isidentify;
         _loc1_.identifyInfo = this.identifyInfo;
         _loc1_.isinlay = this.isinlay;
         _loc1_.stoneid = this.stoneid;
         _loc1_.stoneInfo = this.stoneInfo;
         _loc1_.isstrength = this.isstrength;
         _loc1_.strengthLevel = this.strengthLevel;
         _loc1_.strengthRatio = this.strengthRatio;
         _loc1_.strengthInfo = this.strengthInfo;
         return _loc1_;
      }
      
      public function setSlot(param1:int) : void
      {
         this.slot = param1;
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("CopyItemTaskInfo::encode not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.eqid = param1.readInt();
         this.slot = param1.readInt();
         this.isidentify = param1.readInt();
         if(this.isidentify == 1)
         {
            this.identifyInfo = param1.readUTF();
         }
         this.isinlay = param1.readInt();
         if(this.isinlay == 1)
         {
            this.stoneid = param1.readInt();
            this.stoneInfo = param1.readUTF();
         }
         this.isstrength = param1.readInt();
         if(this.isstrength == 1)
         {
            this.strengthLevel = param1.readInt();
            this.strengthRatio = param1.readInt();
            this.strengthInfo = param1.readUTF();
         }
      }
   }
}

