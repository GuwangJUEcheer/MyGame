package com.mxw.data
{
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.CocoPet;
   import com.mxw.data.item.ItemList;
   import com.mxw.data.spirit.CocoSpirit;
   import flash.utils.ByteArray;
   
   public class CharacterFullInfo implements ISerializable
   {
      
      public var charName:String = "";
      
      public var level:int = 0;
      
      public var def:int = 0;
      
      public var anqiTrigger:int = 0;
      
      public var shengWang:int = 0;
      
      public var familyName:String = "";
      
      public var shenqiItems:ItemList = new ItemList();
      
      public var maxHp:int = 0;
      
      public var atkSpeed:int = 0;
      
      public var hp:int = 0;
      
      public var kunChongItems:ItemList = new ItemList();
      
      public var lunhuiSkills:Array = [];
      
      public var exp:Number = 0;
      
      public var equippedItems:ItemList = new ItemList();
      
      public var mp:int = 0;
      
      public var jinmaiTotalLevel:int = 0;
      
      public var atk:int = 0;
      
      public var lunhuiyanEatCount:int = 0;
      
      public var maxMp:int = 0;
      
      public var spiritList:Array = [];
      
      public var xielunyanStage:int = 1;
      
      public var xielunyanCount:int = 0;
      
      public var wlkSpeed:int = 0;
      
      public var lingQiItems:ItemList = new ItemList();
      
      public var renJuItems:ItemList = new ItemList();
      
      public var skillLevel:int = 0;
      
      public var zq:int = 0;
      
      public var lunhuiyanStage:int = 0;
      
      public var job:int = 0;
      
      public var cid:int = 0;
      
      public var spouseName:String = "";
      
      public var avd:int = 0;
      
      public var bsk:int = 0;
      
      public var anqiMaster:int = 0;
      
      public var jieyinState:int = 1;
      
      public var petLimit:int = 0;
      
      public var face:int = 0;
      
      public var chengjiuPoints:int = 0;
      
      public var jingmaiLevel:int = 0;
      
      public var rouquanState:int = 1;
      
      public var expTotalNeed:Number = 0;
      
      public var ringItems:ItemList = new ItemList();
      
      public var jieyinEatCount:int = 0;
      
      public var crime:int = 0;
      
      public var petList:Array = [];
      
      public var rouquanEatCount:int = 0;
      
      public var anqiStage:int = 0;
      
      public var anqiLevel:int = 0;
      
      public var damageReflect:int = 0;
      
      public var damageReduce:int = 0;
      
      public var ignoreDef:int = 0;
      
      public var roleCatalog:Array = [];
      
      public var petCatalog:Array = [];
      
      public var roleCollected:Array = [];
      
      public var petCollected:Array = [];
      
      public function CharacterFullInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc6_:CocoEquip = null;
         var _loc7_:CocoPet = null;
         var _loc8_:CocoSpirit = null;
         var _loc9_:int = 0;
         this.cid = param1.readInt();
         if(this.cid < 0)
         {
            return;
         }
         this.charName = param1.readUTF();
         this.level = param1.readInt();
         this.job = param1.readShort();
         this.face = param1.readInt();
         this.familyName = param1.readUTF();
         this.spouseName = param1.readUTF();
         this.shengWang = param1.readInt();
         this.crime = param1.readInt();
         this.exp = param1.readDouble();
         this.expTotalNeed = param1.readDouble();
         this.zq = param1.readInt();
         this.petLimit = param1.readInt();
         this.hp = param1.readInt();
         this.maxHp = param1.readInt();
         this.mp = param1.readInt();
         this.maxMp = param1.readInt();
         this.atk = param1.readInt();
         this.def = param1.readInt();
         this.bsk = param1.readInt();
         this.avd = param1.readInt();
         this.atkSpeed = param1.readInt();
         this.wlkSpeed = param1.readInt();
         this.skillLevel = param1.readInt();
         this.jingmaiLevel = param1.readInt();
         this.jinmaiTotalLevel = param1.readInt();
         this.chengjiuPoints = param1.readInt();
         var _loc2_:ItemList = new ItemList();
         _loc2_.decode(param1);
         var _loc3_:int = int(_loc2_.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc6_ = _loc2_[_loc4_];
            if(MathAD.isInRange(_loc6_.position,-199,-1))
            {
               this.equippedItems.push(_loc6_);
            }
            else
            {
               this.kunChongItems.push(_loc6_);
            }
            _loc4_++;
         }
         this.shenqiItems.decode(param1);
         this.ringItems.decode(param1);
         this.petList = new Array();
         var _loc5_:int = param1.readShort();
         _loc4_ = 0;
         while(_loc4_ < _loc5_)
         {
            _loc7_ = new CocoPet();
            _loc7_.decode(param1);
            this.petList.push(_loc7_);
            _loc4_++;
         }
         this.lingQiItems.decode(param1);
         this.renJuItems.decode(param1);
         this.anqiStage = param1.readInt();
         this.anqiLevel = param1.readInt();
         this.anqiMaster = param1.readInt();
         this.anqiTrigger = param1.readInt();
         this.spiritList = new Array();
         _loc5_ = param1.readShort();
         _loc4_ = 0;
         while(_loc4_ < _loc5_)
         {
            _loc8_ = new CocoSpirit();
            _loc8_.decode(param1);
            this.spiritList.push(_loc8_);
            _loc4_++;
         }
         this.xielunyanStage = param1.readInt();
         this.xielunyanCount = param1.readInt();
         this.rouquanState = param1.readInt();
         this.rouquanEatCount = param1.readInt();
         this.lunhuiyanStage = param1.readInt();
         this.lunhuiyanEatCount = param1.readInt();
         _loc5_ = param1.readShort();
         _loc4_ = 0;
         while(_loc4_ < _loc5_)
         {
            _loc9_ = param1.readInt();
            this.lunhuiSkills.push(_loc9_);
            _loc4_++;
         }
         this.jieyinState = param1.readInt();
         this.jieyinEatCount = param1.readInt();
         this.damageReflect = param1.readInt();
         this.damageReduce = param1.readInt();
         this.ignoreDef = param1.readInt();
         this.roleCatalog = new Array();
         if(param1.bytesAvailable >= 4)
         {
            _loc5_ = param1.readInt();
            _loc4_ = 0;
            while(_loc4_ < _loc5_)
            {
               _loc9_ = param1.readInt();
               this.roleCatalog.push(_loc9_);
               _loc4_++;
            }
         }
         this.petCatalog = new Array();
         if(param1.bytesAvailable >= 4)
         {
            _loc5_ = param1.readInt();
            _loc4_ = 0;
            while(_loc4_ < _loc5_)
            {
               _loc9_ = param1.readInt();
               this.petCatalog.push(_loc9_);
               _loc4_++;
            }
         }
         this.roleCollected = new Array();
         if(param1.bytesAvailable >= 4)
         {
            _loc5_ = param1.readInt();
            _loc4_ = 0;
            while(_loc4_ < _loc5_)
            {
               _loc9_ = param1.readInt();
               this.roleCollected.push(_loc9_);
               _loc4_++;
            }
         }
         this.petCollected = new Array();
         if(param1.bytesAvailable >= 4)
         {
            _loc5_ = param1.readInt();
            _loc4_ = 0;
            while(_loc4_ < _loc5_)
            {
               _loc9_ = param1.readInt();
               this.petCollected.push(_loc9_);
               _loc4_++;
            }
         }
      }
   }
}

