package com.mxw.roles.numericalValue
{
   import com.mxw.data.attribute.SubAttrType;
   import com.mxw.data.attribute.SubAttribute;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.CocoItem;
   import flash.utils.Dictionary;
   
   public class CharacterAttribute
   {
      
      public var AVDR:Number = 0;
      
      public var DEFR:Number = 0;
      
      private var _attriMap:Dictionary = new Dictionary();
      
      public var attackSpeedR:int = 0;
      
      public var walkSpeedR:int = 0;
      
      public var MHP:int = 0;
      
      public var ATKR:Number = 0;
      
      public var MHPR:Number = 0;
      
      public var attackSpeed:int = 0;
      
      public var BSK:int = 0;
      
      public var MMPR:Number = 0;
      
      public var DEF:int = 0;
      
      public var AVD:int = 0;
      
      public var MMP:int = 0;
      
      public var ATK:int = 0;
      
      public var walkSpeed:int = 0;
      
      public var BSKR:Number = 0;
      
      public function CharacterAttribute()
      {
         super();
      }
      
      public function removeSubAttibute(param1:SubAttribute) : void
      {
         if(this._attriMap[param1])
         {
            this.removeAttribute(this._attriMap[param1]);
            this._attriMap[param1] = null;
            delete this._attriMap[param1];
         }
      }
      
      public function addAttribute(param1:CharacterAttribute) : void
      {
         this.MHP += param1.MHP;
         this.MMP += param1.MMP;
         this.ATK += param1.ATK;
         this.DEF += param1.DEF;
         this.BSK += param1.BSK;
         this.AVD += param1.AVD;
         this.MHPR += param1.MHPR;
         this.MMPR += param1.MMPR;
         this.ATKR += param1.ATKR;
         this.DEFR += param1.DEFR;
         this.BSKR += param1.BSKR;
         this.AVDR += param1.AVDR;
         this.walkSpeed += param1.walkSpeed;
         this.attackSpeed += param1.attackSpeed;
      }
      
      public function removeAttribute(param1:CharacterAttribute) : void
      {
         this.MHP -= param1.MHP;
         this.MHPR -= param1.MHPR;
         this.MMP -= param1.MMP;
         this.MMPR -= param1.MMPR;
         this.ATK -= param1.ATK;
         this.ATKR -= param1.ATKR;
         this.DEF -= param1.DEF;
         this.DEFR -= param1.DEFR;
         this.BSK -= param1.BSK;
         this.BSKR -= param1.BSKR;
         this.AVD -= param1.AVD;
         this.AVDR -= param1.AVDR;
         this.walkSpeed -= param1.walkSpeed;
         this.attackSpeed -= param1.attackSpeed;
      }
      
      public function remove(param1:CocoItem) : void
      {
         if(this._attriMap[param1])
         {
            this.removeAttribute(this._attriMap[param1]);
            this._attriMap[param1] = null;
            delete this._attriMap[param1];
         }
      }
      
      public function addPetAttribute(param1:*) : void
      {
         var _loc2_:CharacterAttribute = new CharacterAttribute();
         _loc2_.ATK = param1.attack;
         _loc2_.DEF = param1.defend;
         _loc2_.BSK = param1.baoJi;
         _loc2_.AVD = param1.duck;
         _loc2_.MHP = param1.hp;
         _loc2_.MMP = param1.mp;
         _loc2_.attackSpeed = param1.attackSpeed;
         _loc2_.walkSpeed = param1.moveSpeed;
         this.addAttribute(_loc2_);
      }
      
      public function clear() : void
      {
         this.MHP = 0;
         this.MMP = 0;
         this.MHPR = 0;
         this.MMPR = 0;
         this.ATK = 0;
         this.ATKR = 0;
         this.DEF = 0;
         this.DEFR = 0;
         this.BSK = 0;
         this.BSKR = 0;
         this.AVD = 0;
         this.AVDR = 0;
         this.walkSpeed = 0;
         this.attackSpeed = 0;
      }
      
      public function setData(param1:Array) : void
      {
         var _loc2_:CocoEquip = null;
         for each(_loc2_ in param1)
         {
            this.append(_loc2_);
         }
      }
      
      public function append(param1:CocoEquip) : void
      {
         var _loc2_:CharacterAttribute = new CharacterAttribute();
         _loc2_.ATK = param1.getSubArrValue(SubAttrType.ATK);
         _loc2_.DEF = param1.getSubArrValue(SubAttrType.DEF);
         _loc2_.BSK = param1.getSubArrValue(SubAttrType.BSK);
         _loc2_.AVD = param1.getSubArrValue(SubAttrType.AVD);
         _loc2_.MHP = param1.getSubArrValue(SubAttrType.MAXHP);
         _loc2_.MMP = param1.getSubArrValue(SubAttrType.MAXMP);
         _loc2_.attackSpeed = param1.getSubArrValue(SubAttrType.ATK_SPEED);
         _loc2_.walkSpeed = param1.getSubArrValue(SubAttrType.WLK_SPEED);
         if(!this._attriMap[param1])
         {
            this._attriMap[param1] = _loc2_;
            this.addAttribute(_loc2_);
         }
      }
      
      public function appendSubAttribute(param1:SubAttribute) : void
      {
         var _loc2_:CharacterAttribute = new CharacterAttribute();
         _loc2_.ATK = param1.getAtk();
         _loc2_.DEF = param1.getDef();
         _loc2_.BSK = param1.getBsk();
         _loc2_.AVD = param1.getAvd();
         _loc2_.MHP = param1.getMaxHp();
         _loc2_.MMP = param1.getMaxMp();
         _loc2_.attackSpeed = param1.getAtkSpeed();
         _loc2_.walkSpeed = param1.getWlkSpeed();
         if(!this._attriMap[param1])
         {
            this._attriMap[param1] = _loc2_;
            this.addAttribute(_loc2_);
         }
      }
      
      public function removePetAttribute(param1:*) : void
      {
         var _loc2_:CharacterAttribute = new CharacterAttribute();
         _loc2_.ATK = param1.attack;
         _loc2_.DEF = param1.defend;
         _loc2_.BSK = param1.baoJi;
         _loc2_.AVD = param1.duck;
         _loc2_.MHP = param1.hp;
         _loc2_.MMP = param1.mp;
         _loc2_.attackSpeed = param1.attackSpeed;
         _loc2_.walkSpeed = param1.moveSpeed;
         this.removeAttribute(_loc2_);
      }
   }
}

