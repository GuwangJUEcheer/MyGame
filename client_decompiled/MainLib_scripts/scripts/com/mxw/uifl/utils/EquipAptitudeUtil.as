package com.mxw.uifl.utils
{
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.tools.ItemType;
   import com.mxw.data.item.CocoEquip;
   import flash.display.GradientType;
   import flash.display.MovieClip;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.geom.Matrix;
   
   public class EquipAptitudeUtil
   {
      
      public function EquipAptitudeUtil()
      {
         super();
      }
      
      public static function normalizeAptitude(param1:int) : int
      {
         return CocoEquip.normalizeAptitude(param1);
      }
      
      public static function getDisplayAptitude(param1:*) : int
      {
         if(Boolean(param1) && ItemFactory.isMythForgedItem(param1))
         {
            return CocoEquip.APTITUDE_MYTH;
         }
         if(Boolean(param1) && param1.hasOwnProperty("aptitude"))
         {
            return normalizeAptitude(int(param1.aptitude));
         }
         return 0;
      }
      
      public static function isMythAptitude(param1:int) : Boolean
      {
         return normalizeAptitude(param1) == CocoEquip.APTITUDE_MYTH;
      }
      
      public static function hasEquipAnimation(param1:int) : Boolean
      {
         param1 = normalizeAptitude(param1);
         return param1 == CocoEquip.APTITUDE_PURPLE || param1 == CocoEquip.APTITUDE_ORANGE;
      }
      
      public static function hasEquipAnimationByItem(param1:*) : Boolean
      {
         return hasEquipAnimation(getDisplayAptitude(param1));
      }
      
      public static function createEquipAnimationByItem(param1:*) : MovieClip
      {
         var _loc2_:int = getDisplayAptitude(param1);
         if(_loc2_ == CocoEquip.APTITUDE_MYTH && ItemFactory.isMythRainbowItem(param1))
         {
            return new ZBLingHuaBreathGlowF(true);
         }
         if(hasEquipAnimation(_loc2_))
         {
            return new EquipAnimationF();
         }
         return null;
      }
      
      public static function createAptitudeIcon(param1:int) : Sprite
      {
         param1 = normalizeAptitude(param1);
         switch(param1)
         {
            case CocoEquip.APTITUDE_BLUE:
               return new EquipAptitudeGreenF();
            case CocoEquip.APTITUDE_GREEN:
               return new EquipAptitudeBlueF();
            case CocoEquip.APTITUDE_PURPLE:
               return new EquipAptitudePurpleF();
            case CocoEquip.APTITUDE_ORANGE:
               return new UISwfMovieClipAgent("UISwf_EquipAptitudeIcon_EquipAptitudeOrangeF",true).mcIgnoreLoading;
            case CocoEquip.APTITUDE_MYTH:
               return createMythFrame();
            default:
               return null;
         }
      }
      
      public static function shouldHideAptitudeIcon(param1:*) : Boolean
      {
         return Boolean(param1) && (ItemFactory.isItemAYuLian(int(param1.id)) || ItemFactory.isItemAHuiZhang(int(param1.id)) || ItemType.isItemAPetShiZhuang(int(param1.id)));
      }
      
      public static function createAptitudeIconByItem(param1:*) : Sprite
      {
         if(shouldHideAptitudeIcon(param1))
         {
            return null;
         }
         return createAptitudeIcon(getDisplayAptitude(param1));
      }
      
      private static function createMythFrame() : Sprite
      {
         var _loc1_:Sprite = new Sprite();
         var _loc2_:Sprite = new UISwfMovieClipAgent("UISwf_EquipAptitudeIcon_EquipAptitudeOrangeF",true).mcIgnoreLoading;
         var _loc3_:Shape = new Shape();
         var _loc4_:Number = Boolean(_loc2_) && _loc2_.width > 0 ? _loc2_.width : 42;
         var _loc5_:Number = Boolean(_loc2_) && _loc2_.height > 0 ? _loc2_.height : 42;
         drawMythFrame(_loc3_,_loc4_,_loc5_);
         _loc1_.addChild(_loc3_);
         if(_loc2_)
         {
            _loc2_.cacheAsBitmap = true;
            _loc3_.cacheAsBitmap = true;
            _loc1_.addChild(_loc2_);
            _loc3_.mask = _loc2_;
         }
         _loc1_.mouseChildren = _loc1_.mouseEnabled = false;
         return _loc1_;
      }
      
      private static function drawMythFrame(param1:Shape, param2:Number, param3:Number) : void
      {
         var _loc4_:Matrix = new Matrix();
         _loc4_.createGradientBox(param2,param3,0,0,0);
         param1.graphics.beginGradientFill(GradientType.LINEAR,ItemFactory.ZB_LINGHUA_TRUE_COLORS,ItemFactory.ZB_LINGHUA_TRUE_ALPHAS,ItemFactory.ZB_LINGHUA_TRUE_RATIOS,_loc4_);
         param1.graphics.drawRect(0,0,param2,param3);
         param1.graphics.endFill();
      }
   }
}

