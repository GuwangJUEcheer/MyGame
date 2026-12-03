package com.mxw.uifl.controls.skill
{
   import com.mxw.common.API;
   import com.mxw.data.SkillReqTable;
   import com.mxw.game.world.handlers.SkillHandler;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class UpgradeAllSkills
   {
      
      private static const LABEL:String = "一键升级";
      
      private static const BUTTON_WIDTH:int = 72;
      
      private static const BUTTON_HEIGHT:int = 22;
      
      private static const BUTTON_X:int = 560;
      
      private static const BUTTON_Y:int = 34;
      
      private static const FILL_COLOUR:uint = 9067038;
      
      private static const BORDER_COLOUR:uint = 16765562;
      
      private static const TEXT_COLOUR:uint = 16773836;
      
      private static const TEXT_SIZE:int = 12;
      
      public function UpgradeAllSkills()
      {
         super();
      }
      
      public static function attach(param1:Sprite) : void
      {
         var _loc2_:Sprite = new Sprite();
         var _loc3_:TextField = new TextField();
         _loc2_.graphics.lineStyle(1,BORDER_COLOUR);
         _loc2_.graphics.beginFill(FILL_COLOUR);
         _loc2_.graphics.drawRoundRect(0,0,BUTTON_WIDTH,BUTTON_HEIGHT,6,6);
         _loc2_.graphics.endFill();
         _loc3_.defaultTextFormat = new TextFormat("SimSun",TEXT_SIZE,TEXT_COLOUR,true);
         _loc3_.text = LABEL;
         _loc3_.width = BUTTON_WIDTH;
         _loc3_.height = BUTTON_HEIGHT;
         _loc3_.y = (BUTTON_HEIGHT - _loc3_.textHeight) / 2 - 2;
         _loc3_.selectable = false;
         _loc3_.mouseEnabled = false;
         _loc2_.addChild(_loc3_);
         _loc2_.buttonMode = true;
         _loc2_.x = BUTTON_X;
         _loc2_.y = BUTTON_Y;
         _loc2_.addEventListener(MouseEvent.CLICK,upgradeAll);
         param1.addChild(_loc2_);
      }
      
      private static function upgradeAll(param1:MouseEvent) : void
      {
         var _loc2_:Object = null;
         var _loc3_:Number = Number(API.dataCenter.cocoNuts);
         var _loc4_:Number = 0;
         for each(_loc2_ in API.dataCenter.getSkillInfoList())
         {
            if(canUpgrade(_loc2_))
            {
               _loc4_ = Number(SkillReqTable.getSkillReqCoins(_loc2_.skillLevel + 1,_loc2_.id));
               if(_loc3_ >= _loc4_)
               {
                  _loc3_ -= _loc4_;
                  SkillHandler.getInstance().upgradeSkill(_loc2_.id);
               }
            }
         }
      }
      
      private static function canUpgrade(param1:Object) : Boolean
      {
         var _loc2_:int = 0;
         if(param1.id == 0 || param1.skillLevel <= 0 || param1.skillLevel >= SkillReqTable.maxLevel)
         {
            return false;
         }
         _loc2_ = param1.skillLevel + 1;
         return param1.masterLevel >= SkillReqTable.getSkillReqBreath(_loc2_,param1.id) && API.dataCenter.stats.level >= SkillReqTable.getSkillReqLevel(_loc2_);
      }
   }
}

