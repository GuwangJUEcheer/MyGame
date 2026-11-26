package com.mxw.uifl.controls.skill
{
   import com.mxw.common.API;
   import com.mxw.data.SkillReqTable;
   import com.mxw.game.world.handlers.SkillHandler;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;

   /** The 忍术 window's 一键升级 button: every ninjutsu that meets its upgrade conditions is upgraded at once; the server takes each one's gold. */
   public class UpgradeAllSkills
   {

      private static const LABEL:String = "一键升级";

      private static const BUTTON_WIDTH:int = 72;

      private static const BUTTON_HEIGHT:int = 22;

      private static const BUTTON_X:int = 560;

      private static const BUTTON_Y:int = 34;

      private static const FILL_COLOUR:uint = 0x8A5A1E;

      private static const BORDER_COLOUR:uint = 0xFFD27A;

      private static const TEXT_COLOUR:uint = 0xFFF2CC;

      private static const TEXT_SIZE:int = 12;

      public static function attach(window:Sprite) : void
      {
         var button:Sprite = new Sprite();
         var label:TextField = new TextField();
         button.graphics.lineStyle(1,BORDER_COLOUR);
         button.graphics.beginFill(FILL_COLOUR);
         button.graphics.drawRoundRect(0,0,BUTTON_WIDTH,BUTTON_HEIGHT,6,6);
         button.graphics.endFill();
         label.defaultTextFormat = new TextFormat("SimSun",TEXT_SIZE,TEXT_COLOUR,true);
         label.text = LABEL;
         label.width = BUTTON_WIDTH;
         label.height = BUTTON_HEIGHT;
         label.y = (BUTTON_HEIGHT - label.textHeight) / 2 - 2;
         label.selectable = false;
         label.mouseEnabled = false;
         button.addChild(label);
         button.buttonMode = true;
         button.x = BUTTON_X;
         button.y = BUTTON_Y;
         button.addEventListener(MouseEvent.CLICK,upgradeAll);
         window.addChild(button);
      }

      private static function upgradeAll(event:MouseEvent) : void
      {
         var skill:Object = null;
         var gold:Number = Number(API.dataCenter.cocoNuts);
         var cost:Number = 0;
         for each(skill in API.dataCenter.getSkillInfoList())
         {
            if(canUpgrade(skill))
            {
               cost = Number(SkillReqTable.getSkillReqCoins(skill.skillLevel + 1,skill.id));
               if(gold >= cost)
               {
                  gold -= cost;
                  SkillHandler.getInstance().upgradeSkill(skill.id);
               }
            }
         }
      }

      private static function canUpgrade(skill:Object) : Boolean
      {
         var next:int = 0;
         if(skill.id == 0 || skill.skillLevel <= 0 || skill.skillLevel >= SkillReqTable.maxLevel)
         {
            return false;
         }
         next = skill.skillLevel + 1;
         return skill.masterLevel >= SkillReqTable.getSkillReqBreath(next,skill.id) && API.dataCenter.stats.level >= SkillReqTable.getSkillReqLevel(next);
      }
   }
}
