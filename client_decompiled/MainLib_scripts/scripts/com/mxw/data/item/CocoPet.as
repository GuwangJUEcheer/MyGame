package com.mxw.data.item
{
   import com.mxw.data.skill.SkillInfo;
   import flash.utils.ByteArray;
   
   public dynamic class CocoPet extends CocoItem
   {
      
      public static const STATUS_NORMAL:int = 0;
      
      public static const STATUS_SUMMON:int = 1;
      
      public static const STATUS_ATTACK:int = 2;
      
      public var level:int;
      
      public var potentialRealApStr:int;
      
      public var name:String;
      
      public var charId:int;
      
      public var lingZhuNum:int;
      
      public var zhufu:int;
      
      public var aptitude:int;
      
      public var savvy:int;
      
      public var foothold:int;
      
      public var stance:int;
      
      public var potentialTotalApDef:int;
      
      public var faithReal:int;
      
      public var potentialTotalApDex:int;
      
      public var potentialTotalApAtk:int;
      
      public var skills:Array;
      
      public var equips:Array;
      
      public var expReal:int;
      
      public var potentialTotalApStr:int;
      
      public var face:int;
      
      public var potentialRealApDef:int;
      
      public var potentialRealApDex:int;
      
      public var potentialRealApAtk:int;
      
      public var status:int = 0;
      
      public function CocoPet(param1:int = 0, param2:int = 0, param3:int = 0, param4:Number = 0, param5:String = "")
      {
         super(param1,param2,param3,param5);
         this.uniqueId_ = param4;
      }
      
      public function get petId() : int
      {
         return id_;
      }
      
      public function updateStatus() : void
      {
         if(position == 0)
         {
            this.status = CocoPet.STATUS_SUMMON;
         }
         else if(position == 125)
         {
            this.status = CocoPet.STATUS_ATTACK;
         }
         else
         {
            this.status = CocoPet.STATUS_NORMAL;
         }
      }
      
      override public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      override public function get type() : int
      {
         return CocoItem.PET;
      }
      
      public function get petSkin() : int
      {
         return this.face == 0 ? itemId : this.face;
      }
      
      override public function decode(param1:ByteArray) : void
      {
         var _loc5_:int = 0;
         var _loc6_:CocoEquip = null;
         var _loc7_:SkillInfo = null;
         super.decode(param1);
         this.charId = param1.readInt();
         this.uniqueId_ = param1.readDouble();
         this.name = param1.readUTF();
         this.level = param1.readInt();
         this.stance = param1.readInt();
         this.foothold = param1.readInt();
         this.zhufu = param1.readInt();
         this.aptitude = param1.readInt();
         this.savvy = param1.readInt();
         this.expReal = param1.readInt();
         this.faithReal = param1.readInt();
         this.potentialRealApAtk = param1.readInt();
         this.potentialRealApDef = param1.readInt();
         this.potentialRealApDex = param1.readInt();
         this.potentialRealApStr = param1.readInt();
         this.potentialTotalApAtk = param1.readInt();
         this.potentialTotalApDef = param1.readInt();
         this.potentialTotalApDex = param1.readInt();
         this.potentialTotalApStr = param1.readInt();
         this.face = param1.readInt();
         this.equips = new Array();
         var _loc2_:int = param1.readInt();
         var _loc3_:int = 0;
         _loc3_ = 0;
         while(_loc3_ < _loc2_)
         {
            _loc5_ = param1.readByte();
            _loc6_ = new CocoEquip();
            _loc6_.decode(param1);
            this.equips.push(_loc6_);
            _loc3_++;
         }
         this.skills = new Array();
         var _loc4_:int = param1.readInt();
         _loc3_ = 0;
         while(_loc3_ < _loc4_)
         {
            _loc7_ = new SkillInfo();
            _loc7_.decode(param1);
            this.skills.push(_loc7_);
            _loc3_++;
         }
         this.lingZhuNum = param1.readInt();
         this.updateStatus();
      }
      
      override public function clone() : IItem
      {
         var _loc3_:CocoEquip = null;
         var _loc4_:CocoEquip = null;
         var _loc5_:SkillInfo = null;
         var _loc6_:SkillInfo = null;
         var _loc1_:CocoPet = new CocoPet(this.id_,this.position_,this.quantity_,this.uniqueId_,this.owner_);
         _loc1_.moneyType_ = this.moneyType_;
         _loc1_.canTrade_ = this.canTrade_;
         _loc1_.charId = this.charId;
         _loc1_.uniqueId_ = this.uniqueId_;
         _loc1_.name = this.name;
         _loc1_.level = this.level;
         _loc1_.stance = this.stance;
         _loc1_.foothold = this.foothold;
         _loc1_.zhufu = this.zhufu;
         _loc1_.aptitude = this.aptitude;
         _loc1_.aptitude = this.aptitude;
         _loc1_.savvy = this.savvy;
         _loc1_.faithReal = this.faithReal;
         _loc1_.expReal = this.expReal;
         _loc1_.potentialRealApAtk = this.potentialRealApAtk;
         _loc1_.potentialRealApDef = this.potentialRealApDef;
         _loc1_.potentialRealApDex = this.potentialRealApDex;
         _loc1_.potentialRealApStr = this.potentialRealApStr;
         _loc1_.potentialTotalApAtk = this.potentialTotalApAtk;
         _loc1_.potentialTotalApDef = this.potentialTotalApDef;
         _loc1_.potentialTotalApDex = this.potentialTotalApDex;
         _loc1_.potentialTotalApStr = this.potentialTotalApStr;
         _loc1_.face = this.face;
         _loc1_.equips = new Array();
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < this.equips.length)
         {
            _loc3_ = this.equips[_loc2_];
            _loc4_ = CocoEquip(_loc3_.clone());
            _loc1_.equips.push(_loc4_);
            _loc2_++;
         }
         _loc1_.skills = new Array();
         _loc2_ = 0;
         while(_loc2_ < this.skills.length)
         {
            _loc5_ = new SkillInfo();
            _loc6_ = this.skills[_loc2_];
            _loc5_.id = _loc6_.id;
            _loc5_.skillLevel = _loc6_.skillLevel;
            _loc5_.masterLevel = _loc6_.masterLevel;
            _loc1_.skills.push(_loc5_);
            _loc2_++;
         }
         return _loc1_;
      }
   }
}

