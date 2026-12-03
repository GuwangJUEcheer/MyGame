package com.mxw.uifl.controls.familly
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.events.FamillyPetItemSelectEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class FamillyPetWindowItem extends Sprite
   {
      
      public static const STATE_NOTSELECTED:int = 0;
      
      public static const STATE_SELECTED:int = 1;
      
      public static const STATE_OVER:int = 2;
      
      public static const STATE_HAPPENING:int = 3;
      
      public var time:String;
      
      private var _state:int = 0;
      
      private var _index:int;
      
      public var day:int;
      
      private var checkBox:MCheckBoxF;
      
      private var stateText:MGlowLabel;
      
      private var _isEnable:Boolean = true;
      
      public function FamillyPetWindowItem(param1:int)
      {
         super();
         this._index = param1;
         this.init();
      }
      
      public function changeState(param1:int) : void
      {
         switch(param1)
         {
            case FamillyPetWindowItem.STATE_NOTSELECTED:
               this.stateText.text = "";
               this.checkBox.selected = false;
               break;
            case FamillyPetWindowItem.STATE_OVER:
               this.stateText.text = LangUtil.get("FAMILLY_PET_WINDOW_STATE_OVER");
               this.stateText.color = UIConfig.UI_WHITE;
               this.checkBox.selected = true;
               break;
            case FamillyPetWindowItem.STATE_SELECTED:
               this.stateText.text = LangUtil.get("FAMILLY_PET_WINDOW_STATE_SELECTED");
               this.stateText.color = UIConfig.UI_GREEN;
               this.checkBox.selected = true;
               break;
            case FamillyPetWindowItem.STATE_HAPPENING:
               this.stateText.text = LangUtil.get("FAMILLY_PET_WINDOW_STATE_HAPPENGING");
               this.stateText.color = UIConfig.UI_YELLOW;
               this.checkBox.selected = true;
         }
      }
      
      public function enable() : void
      {
         if(!this._isEnable)
         {
            this.checkBox.mouseEnabled = true;
            if(this.checkBox.upSkin)
            {
               this.checkBox.upSkin.visible = true;
               this._isEnable = true;
            }
         }
      }
      
      public function initItemText(param1:int, param2:String) : void
      {
         this.day = param1;
         this.time = param2;
         switch(param1)
         {
            case 1:
               this.checkBox.text = LangUtil.get("COMMON_MONDAY");
               break;
            case 2:
               this.checkBox.text = LangUtil.get("COMMON_TUESDAY");
               break;
            case 3:
               this.checkBox.text = LangUtil.get("COMMON_WEDNESDAY");
               break;
            case 4:
               this.checkBox.text = LangUtil.get("COMMON_THURSDAY");
               break;
            case 5:
               this.checkBox.text = LangUtil.get("COMMON_FRIDAY");
               break;
            case 6:
               this.checkBox.text = LangUtil.get("COMMON_SATURDAY");
               break;
            case 7:
               this.checkBox.text = LangUtil.get("COMMON_SUNDAY");
         }
         this.checkBox.text += param2;
         this.checkBox.text += LangUtil.get("COMMON_BEGIN");
      }
      
      public function get state() : int
      {
         return this._state;
      }
      
      private function init() : void
      {
         this.checkBox = new MCheckBoxF();
         this.checkBox.x = 30;
         this.checkBox.isScale9Grid = false;
         this.checkBox.width = 140;
         addChild(this.checkBox);
         this.checkBox.selected = false;
         this.checkBox.textColor = UIConfig.UI_WHITE;
         this.checkBox.addEventListener(MouseEvent.MOUSE_UP,this.checkBoxChangeHandler,false,0,true);
         this.stateText = new MGlowLabel();
         this.stateText.color = UIConfig.UI_GREEN;
         this.stateText.adjustContent = false;
         this.stateText.width = 45;
         this.stateText.setPosition(this.checkBox.x + this.checkBox.width,this.checkBox.y);
         this.stateText.text = "";
         addChild(this.stateText);
      }
      
      public function get index() : int
      {
         return this._index;
      }
      
      private function checkBoxChangeHandler(param1:MouseEvent) : void
      {
         EventManager.dispatchEvent(new FamillyPetItemSelectEvent(FamillyPetItemSelectEvent.FamillyPetItemSelect,this._index));
      }
      
      public function set state(param1:int) : void
      {
         if(param1 != this.state)
         {
            this._state = param1;
            this.changeState(this._state);
         }
      }
      
      public function disable() : void
      {
         if(this._isEnable)
         {
            this.checkBox.mouseEnabled = false;
            if(this.checkBox.upSkin)
            {
               this.checkBox.upSkin.visible = false;
               this._isEnable = false;
            }
         }
      }
      
      public function set index(param1:int) : void
      {
         this._index = param1;
      }
   }
}

