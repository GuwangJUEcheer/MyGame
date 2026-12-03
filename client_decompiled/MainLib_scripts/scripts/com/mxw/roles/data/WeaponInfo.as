package com.mxw.roles.data
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.tools.ImgType;
   
   public class WeaponInfo
   {
      
      public var tuc:int;
      
      public var reqLUK:int;
      
      public var sfx:int;
      
      public var drop:*;
      
      public var incSpeed:int;
      
      public var reqLevel:int;
      
      public var incMAD:int;
      
      public var repair:*;
      
      public var tradeBlock:int;
      
      public var reqDEX:int;
      
      public var id:int;
      
      public var only:int;
      
      public var incINT:int;
      
      public var reqSTR:int;
      
      public var notSale:int;
      
      public var reqJob:int;
      
      public var cash:int;
      
      public var incACC:int;
      
      public var incLUK:int;
      
      public var attack:int;
      
      public var price:int;
      
      public var knockback:int;
      
      public var walk:int;
      
      public var incPAD:int;
      
      public var stand:int;
      
      public var incDEX:int;
      
      public var afterImage:String;
      
      public var islot:int;
      
      public var attackSpeed:int;
      
      public var iconRaw:String;
      
      public var reqINT:int;
      
      public var incSTR:int;
      
      public var icon:String;
      
      public var vslot:int;
      
      public function WeaponInfo(param1:int)
      {
         var _loc3_:Object = null;
         var _loc4_:String = null;
         super();
         this.id = param1;
         var _loc2_:Object = ImgUtil.getImg(ImgType.EquipA,param1);
         if(Boolean(_loc2_) && Boolean(_loc2_.info))
         {
            _loc3_ = _loc2_.info;
            for(_loc4_ in _loc3_)
            {
               if(this.hasOwnProperty(_loc4_))
               {
                  this[_loc4_] = _loc3_[_loc4_];
               }
            }
         }
      }
      
      public static function getWeaponInfo(param1:int) : WeaponInfo
      {
         return InstanceManager.createUniqueInstance(WeaponInfo,param1,[param1]);
      }
   }
}

