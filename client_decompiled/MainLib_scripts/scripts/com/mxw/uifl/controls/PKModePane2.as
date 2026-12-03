package com.mxw.uifl.controls
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.events.PKEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class PKModePane2 extends Sprite
   {
      
      private var _peaceButton:PkItem;
      
      private var _selectedBtn:PkItem;
      
      private var _troopButton:PkItem;
      
      private var buttons:Array;
      
      private var _gloablButton:PkItem;
      
      private var _famillyButton:PkItem;
      
      public function PKModePane2()
      {
         super();
         this.createChildren();
      }
      
      private function setSelectdItem(param1:PkItem) : void
      {
         if(this._selectedBtn)
         {
            this._selectedBtn.selected = false;
            this._selectedBtn = param1;
            this._selectedBtn.selected = true;
         }
      }
      
      public function setCheck(param1:int) : void
      {
         this.setSelectdItem(this.buttons[param1]);
      }
      
      private function onCheckPKMode(param1:MouseEvent) : void
      {
         var _loc3_:PKEvent = null;
         var _loc2_:PkItem = param1.currentTarget as PkItem;
         if(_loc2_ != this._selectedBtn)
         {
            this.setSelectdItem(_loc2_);
            _loc3_ = new PKEvent(PKEvent.CHANGE_MODE);
            _loc3_.pkMode = this.buttons.indexOf(_loc2_);
            EventManager.dispatchEvent(_loc3_);
         }
         if(parent)
         {
            parent.removeChild(this);
         }
      }
      
      private function createChildren() : void
      {
         var _loc1_:DisplayObject = new MYellow_background();
         _loc1_.width = 390;
         _loc1_.height = 106;
         addChild(_loc1_);
         this._peaceButton = new PkItem(PeaceButton,CN.HEPING_MODE,UIConfig.UI_YELLOW,_loc1_.width - 10);
         this._peaceButton.x = 5;
         this._peaceButton.y = 5;
         addChild(this._peaceButton);
         this._troopButton = new PkItem(TroopButton,CN.ZUDUI_MODE,UIConfig.UI_BLUE,_loc1_.width - 10);
         this._troopButton.x = 5;
         this._troopButton.y = this._peaceButton.y + this._peaceButton.height;
         addChild(this._troopButton);
         this._famillyButton = new PkItem(FamillyButton,CN.JIZU_MODE,UIConfig.UI_GREEN,_loc1_.width - 10);
         this._famillyButton.x = 5;
         this._famillyButton.y = this._troopButton.y + this._troopButton.height;
         addChild(this._famillyButton);
         this._gloablButton = new PkItem(GloablButton,CN.QUANTI_MODE,UIConfig.UI_RED,_loc1_.width - 10);
         this._gloablButton.x = 5;
         this._gloablButton.y = this._famillyButton.y + this._famillyButton.height;
         addChild(this._gloablButton);
         this._peaceButton.addEventListener(MouseEvent.CLICK,this.onCheckPKMode);
         this._troopButton.addEventListener(MouseEvent.CLICK,this.onCheckPKMode);
         this._famillyButton.addEventListener(MouseEvent.CLICK,this.onCheckPKMode);
         this._gloablButton.addEventListener(MouseEvent.CLICK,this.onCheckPKMode);
         this.buttons = [null,this._peaceButton,this._troopButton,this._famillyButton,this._gloablButton];
      }
   }
}

import com.mxw.uifl.base.controls.MButton3;
import com.mxw.uifl.base.controls.MGlowLabel;
import flash.display.DisplayObject;
import flash.display.Sprite;
import flash.events.MouseEvent;

class PkItem extends Sprite
{
   
   public var btn:MButton3;
   
   public var label:MGlowLabel;
   
   private var _selectedSkin:Sprite;
   
   private var _selected:Boolean;
   
   public function PkItem(param1:Class, param2:String, param3:uint, param4:Number)
   {
      var _loc5_:DisplayObject = null;
      super();
      this.btn = new param1();
      this.label = new MGlowLabel();
      this.label.color = param3;
      this.label.adjustContent = false;
      this.label.setPosition(this.btn.x + this.btn.width,this.btn.y);
      this.label.width = param4 - this.label.x - 3;
      this.label.text = param2;
      _loc5_ = new LineHPicF();
      _loc5_.x = 3;
      _loc5_.width = param4;
      _loc5_.y = this.btn.y + this.btn.height;
      this._selectedSkin = new MSelected_background1();
      this._selectedSkin.width = _loc5_.width + 2;
      this._selectedSkin.height = _loc5_.y + _loc5_.height;
      this._selectedSkin.mouseEnabled = false;
      this._selectedSkin.visible = false;
      addChild(this.btn);
      addChild(this.label);
      addChild(_loc5_);
      addChild(this._selectedSkin);
      buttonMode = useHandCursor = true;
      addEventListener(MouseEvent.ROLL_OUT,this.outHandler,false,0,true);
      addEventListener(MouseEvent.ROLL_OVER,this.overHandler,false,0,true);
   }
   
   private function overHandler(param1:MouseEvent) : void
   {
      this._selectedSkin.visible = true;
   }
   
   private function outHandler(param1:MouseEvent) : void
   {
      this._selectedSkin.visible = this._selected;
   }
   
   public function set selected(param1:Boolean) : void
   {
      if(this._selected != param1)
      {
         this._selected = param1;
         this._selectedSkin.visible = this._selected;
      }
   }
}
