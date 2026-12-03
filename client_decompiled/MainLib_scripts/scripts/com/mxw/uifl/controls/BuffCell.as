package com.mxw.uifl.controls
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.base.controls.tips.MToolTipTextWithTitle;
   import com.mxw.uifl.base.core.BUI;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.BuffEvent;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   
   public class BuffCell extends BUI
   {
      
      private static const MAX_TIME:Number = 2100000000000;
      
      private var _isAutoRemove:Boolean;
      
      private var isFlashed:Boolean;
      
      private var _skill:Object;
      
      private var toolTip:MToolTip;
      
      private var iconBg:Sprite;
      
      private var buffLabelTimer:Timer;
      
      private var pastBuffTimeMillisecond:Number;
      
      private var coolDownSprite:GirdCool;
      
      private var pastBuffTime:int;
      
      private var buffLabelFlashTimer:Timer;
      
      private var icon:Sprite;
      
      private var buffLabelAlpha:Number = 0.5;
      
      public function BuffCell()
      {
         super();
      }
      
      private function updateItemToolTip() : void
      {
         var _loc1_:Object = null;
         if(this._skill.remainTime > 0 && Boolean(this.toolTip))
         {
            this.coolDownSprite.setCoolDown(this._skill.totalTime - this._skill.remainTime,this._skill.totalTime);
            _loc1_ = {
               "title":this._skill.name,
               "desc":this._skill.desc + "<br/>" + CN.SPARE_CAPACITY + this.skill.remainTime + "/" + this.skill.totalTime
            };
            MToolTipTextWithTitle(this.toolTip).updateValue(_loc1_);
         }
      }
      
      private function createCoolDownSprite() : void
      {
         if(!this.coolDownSprite)
         {
            this.coolDownSprite = new GirdCool(0,0.4,40,10,false);
            addChild(this.coolDownSprite);
         }
         width = 40;
         height = 40;
      }
      
      public function updateItemData(param1:Object, param2:Boolean = true) : void
      {
         alpha = 1;
         this._skill = param1;
         this.pastBuffTimeMillisecond = param1.totalTime - param1.remainTime;
         this._isAutoRemove = param2;
         this.updateItemToolTip();
      }
      
      private function resetTimer() : void
      {
         if(this.buffLabelFlashTimer)
         {
            this.buffLabelFlashTimer.stop();
            this.buffLabelFlashTimer.removeEventListener(TimerEvent.TIMER,this.__onFlashTick);
            this.buffLabelFlashTimer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.__onFlashComplete);
            this.buffLabelFlashTimer = null;
         }
         this.removeCD();
      }
      
      public function removeData() : void
      {
         while(numChildren > 0)
         {
            this.removeChildAt(numChildren - 1);
         }
         this.resetTimer();
         this.removeToolTip();
      }
      
      public function updateFamilyData(param1:Object, param2:Boolean = true) : void
      {
         var _loc4_:int = 0;
         if(Boolean(this.icon) && Boolean(this.iconBg))
         {
            this.iconBg.removeChild(this.icon);
            this.icon = null;
            if(this.iconBg)
            {
               removeChild(this.iconBg);
            }
         }
         this.removeToolTip();
         if(this.icon == null)
         {
            this.iconBg = new MGrid_background();
            this.icon = param1.icon;
            _loc4_ = int(param1.skillId) / 1000000;
            if(_loc4_ == 9)
            {
               this.icon.x = this.iconBg.width - this.icon.width >> 1;
               this.icon.y = this.iconBg.height - this.icon.height >> 1;
            }
            else
            {
               this.icon.x = this.icon.y = 3;
            }
            this.iconBg.addChild(this.icon);
            addChildAt(this.iconBg,0);
         }
         this._isAutoRemove = param2;
         var _loc3_:Object = {
            "title":param1.name,
            "desc":param1.desc
         };
         this.toolTip = MToolTipTextWithTitle.createToolTip(PopUpMananger.stage,this,_loc3_);
      }
      
      public function get skill() : Object
      {
         return this._skill;
      }
      
      public function updateSkillData(param1:Object, param2:Boolean = true) : void
      {
         alpha = 1;
         this.isFlashed = false;
         param1.totalTime *= 1000;
         param1.remainTime *= 1000;
         this._skill = param1;
         this.pastBuffTimeMillisecond = param1.totalTime - param1.remainTime;
         this._isAutoRemove = param2;
         this.resetTimer();
      }
      
      private function updateToolTip(param1:Number) : void
      {
         var _loc2_:Object = null;
         if(param1 >= MAX_TIME)
         {
            this.removeCD();
            return;
         }
         if(param1 >= 0 && param1 < MAX_TIME && Boolean(this.toolTip))
         {
            _loc2_ = {
               "title":this._skill.name,
               "desc":this._skill.desc + "<br/>" + BaseUtil.getLeftTimeText(param1)
            };
            MToolTipTextWithTitle(this.toolTip).updateValue(_loc2_);
         }
      }
      
      public function setCD(param1:int) : void
      {
         var _loc2_:Number = this._skill.totalTime - this.pastBuffTimeMillisecond;
         if(_loc2_ > 0)
         {
            if(this._skill.type == BuffPane.TYPE_SKILL && _loc2_ < MAX_TIME)
            {
               this.pastBuffTimeMillisecond += param1;
               if(!this.coolDownSprite)
               {
                  this.createCoolDownSprite();
               }
               this.coolDownSprite.setCoolDown(this.pastBuffTimeMillisecond,this._skill.totalTime);
               this.updateToolTip(this._skill.totalTime - this.pastBuffTimeMillisecond);
            }
         }
         else
         {
            if(!this.isFlashed)
            {
               this.buffLabelFlashTimer = new Timer(120,10);
               this.buffLabelFlashTimer.addEventListener(TimerEvent.TIMER,this.__onFlashTick,false,0,true);
               this.buffLabelFlashTimer.addEventListener(TimerEvent.TIMER_COMPLETE,this.__onFlashComplete,false,0,true);
               this.buffLabelFlashTimer.start();
            }
            this.isFlashed = true;
         }
      }
      
      private function __onFlashComplete(param1:TimerEvent) : void
      {
         var _loc2_:BuffEvent = null;
         if(this._isAutoRemove)
         {
            this.removeData();
            _loc2_ = new BuffEvent(BuffEvent.OVER);
            _loc2_.skillId = this._skill.skillId;
            dispatchEvent(_loc2_);
         }
      }
      
      private function __onFlashTick(param1:Event) : void
      {
         this.buffLabelAlpha = this.buffLabelAlpha == 0.5 ? 1 : 0.5;
         alpha = this.buffLabelAlpha;
      }
      
      private function removeCD() : void
      {
         if(this.coolDownSprite)
         {
            this.coolDownSprite.destroy();
            this.coolDownSprite = null;
         }
      }
      
      public function setData(param1:Object, param2:Boolean = true) : void
      {
         var _loc4_:int = 0;
         this.removeData();
         alpha = 1;
         this.isFlashed = false;
         if(param1.type == BuffPane.TYPE_SKILL)
         {
            param1.totalTime *= 1000;
            param1.remainTime *= 1000;
         }
         this.pastBuffTimeMillisecond = param1.totalTime - param1.remainTime;
         this._isAutoRemove = param2;
         if(this.icon == null)
         {
            this.iconBg = new MGrid_background();
            this.icon = param1.icon;
            _loc4_ = int(param1.skillId) / 1000000;
            if(_loc4_ == 9)
            {
               this.icon.x = this.iconBg.width - this.icon.width >> 1;
               this.icon.y = this.iconBg.height - this.icon.height >> 1;
            }
            else if(_loc4_ > 9)
            {
               this.icon.x = this.iconBg.width - this.icon.width >> 1;
               this.icon.y = this.iconBg.height - this.icon.height >> 1;
            }
            else if(param1.hasOwnProperty("pos"))
            {
               this.icon.x = 0;
               this.icon.y = 0;
            }
            else
            {
               this.icon.x = this.icon.y = 3;
            }
            this.iconBg.addChild(this.icon);
            addChildAt(this.iconBg,0);
         }
         var _loc3_:Object = {
            "title":param1.name,
            "desc":param1.desc
         };
         this.toolTip = MToolTipTextWithTitle.createToolTip(PopUpMananger.stage,this,_loc3_);
         if(param1.type == BuffPane.TYPE_SKILL && param1.totalTime < MAX_TIME || param1.type == BuffPane.TYPE_ITEM)
         {
            this.createCoolDownSprite();
         }
         this._skill = param1;
         switch(param1.type)
         {
            case BuffPane.TYPE_SKILL:
            case BuffPane.TYPE_FAMILY:
               break;
            case BuffPane.TYPE_ITEM:
               this.updateItemToolTip();
         }
      }
      
      public function forceUpdateToolTip() : void
      {
         var _loc1_:Object = {
            "title":this._skill.name,
            "desc":this._skill.desc + "<br/>"
         };
         MToolTipTextWithTitle(this.toolTip).updateValue(_loc1_);
      }
      
      private function removeToolTip() : void
      {
         if(this.toolTip != null)
         {
            this.toolTip.removeTip();
            this.toolTip = null;
         }
      }
   }
}

