package com.mxw.uifl.base.controls
{
   import com.mxw.common.API;
   import com.mxw.uifl.base.events.MPopupMenuEvent;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class MPopupMenu extends Sprite
   {
      
      private static const MARGIN:int = 3;
      
      private var bgWidth:int;
      
      private var _data:Object;
      
      private var _background:Sprite;
      
      private var totalMargin:int;
      
      private var _menuWidth:int;
      
      private var _btns:Array;
      
      public function MPopupMenu(param1:Array, param2:int = 0, param3:Sprite = null)
      {
         super();
         this.totalMargin = MARGIN << 1;
         this._menuWidth = param2;
         this._btns = [];
         this.init(param1,param3);
         this.addEventListener(Event.ADDED_TO_STAGE,this.onAddTostageHand);
         this.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemoveHand);
      }
      
      private function draw() : void
      {
         var _loc1_:int = 0;
         var _loc3_:* = undefined;
         var _loc4_:int = 0;
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < this._background.numChildren)
         {
            _loc3_ = this._background.getChildAt(_loc2_);
            if(_loc3_ is MButton)
            {
               _loc3_.x = 3;
               _loc3_.y = _loc1_ + 3;
               _loc1_ += _loc3_.height;
               if(this._menuWidth > 0)
               {
                  this.bgWidth = this._menuWidth;
               }
               else
               {
                  _loc4_ = _loc3_.width + this.totalMargin;
                  this.bgWidth = _loc4_ > this.bgWidth ? _loc4_ : this.bgWidth;
               }
            }
            else if(_loc3_ is LineHPicF)
            {
               _loc3_.y = _loc1_ + 6;
               _loc1_ += _loc3_.height + 3;
            }
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < this._background.numChildren)
         {
            _loc3_ = this._background.getChildAt(_loc2_);
            if(_loc3_ is MButton)
            {
               _loc3_.width = this.bgWidth - this.totalMargin;
            }
            else if(_loc3_ is LineHPicF)
            {
               _loc3_.width = this.bgWidth - 6;
               _loc3_.x = this.bgWidth - _loc3_.width >> 1;
            }
            _loc2_++;
         }
         this._background.width = this.bgWidth;
         this._background.height = _loc1_ + this.totalMargin;
         if(this._background is MPopupMenu_background)
         {
            this._background.width += 4;
            this._background.height += 5;
         }
         graphics.beginFill(0,0);
         graphics.drawRect(0,0,this._background.width,this._background.height);
         graphics.endFill();
      }
      
      public function setEnable(param1:Array, param2:Boolean) : void
      {
         var _loc3_:int = 0;
         while(_loc3_ < this._background.numChildren)
         {
            if(this._background.getChildAt(_loc3_) is MButton)
            {
               if(param1.indexOf(MButton(this._background.getChildAt(_loc3_)).text) != -1)
               {
                  MButton(this._background.getChildAt(_loc3_)).enabled = param2;
               }
            }
            _loc3_++;
         }
      }
      
      private function onBtnClick(param1:MouseEvent) : void
      {
         var _loc2_:MPopupMenuEvent = new MPopupMenuEvent(MPopupMenuEvent.UI_MENU_ITEM_CLICK,true);
         _loc2_.itemText = param1.target.text;
         _loc2_.index = param1.target.name;
         _loc2_.object = this._data;
         dispatchEvent(_loc2_);
         this.destroy();
      }
      
      public function resetItem(param1:Array) : void
      {
         while(this.numChildren)
         {
            this.removeChildAt(0);
         }
         this._btns = [];
         this.init(param1);
      }
      
      private function onRemoveHand(param1:Event) : void
      {
         API.stage.removeEventListener(MouseEvent.CLICK,this.onClickHand);
      }
      
      private function onAddTostageHand(param1:Event) : void
      {
         API.stage.addEventListener(MouseEvent.CLICK,this.onClickHand);
      }
      
      private function init(param1:Array, param2:Sprite = null) : void
      {
         var _loc4_:Object = null;
         var _loc5_:String = null;
         var _loc6_:uint = 0;
         var _loc7_:MButton = null;
         var _loc8_:Sprite = null;
         if(!param2)
         {
            this._background = new MPopupMenu_background();
         }
         else
         {
            this._background = param2;
         }
         var _loc3_:int = 0;
         for each(_loc4_ in param1)
         {
            _loc5_ = "";
            _loc6_ = 16777215;
            if(_loc4_ is String)
            {
               _loc5_ = _loc4_ as String;
            }
            else
            {
               _loc5_ = _loc4_.name;
               _loc6_ = uint(_loc4_.color);
            }
            if(_loc5_ != "")
            {
               _loc7_ = new MPopupMenuButtonF();
               _loc7_.text = _loc5_;
               _loc7_.name = _loc3_ + "";
               _loc7_.isScale9Grid = this._menuWidth == 0;
               _loc7_.textFilters = null;
               _loc7_.upTextColor = _loc7_.overTextColor = _loc7_.downTextColor = _loc6_;
               _loc7_.addEventListener(MouseEvent.CLICK,this.onBtnClick);
               this._btns.push(_loc7_);
               this._background.addChild(_loc7_);
               _loc3_++;
            }
            else
            {
               _loc8_ = new LineHPicF();
               _loc8_.x = 3;
               this._background.addChild(_loc8_);
            }
         }
         this.draw();
         addChild(this._background);
      }
      
      public function getData() : Object
      {
         return this._data;
      }
      
      public function setToolTip(param1:Array) : void
      {
         var _loc3_:MButton = null;
         var _loc2_:int = 0;
         for each(_loc3_ in this._btns)
         {
            MToolTipText.createToolTip(PopUpMananger.stage,_loc3_,param1[_loc2_]);
            _loc2_++;
         }
      }
      
      private function onClickHand(param1:MouseEvent) : void
      {
         if(param1.target is MPopupMenuButtonF == false)
         {
            this.destroy();
         }
      }
      
      public function destroy() : void
      {
         if(API.stage)
         {
            API.stage.removeEventListener(MouseEvent.CLICK,this.onClickHand);
         }
         if(parent)
         {
            parent.removeChild(this);
         }
      }
      
      public function setData(param1:Object) : void
      {
         this._data = param1;
      }
      
      public function removeMenuItem(param1:String) : void
      {
         var _loc2_:MButton = null;
         var _loc3_:int = 0;
         for each(_loc2_ in this._btns)
         {
            if(_loc2_.text == param1)
            {
               this._background.removeChild(_loc2_);
               _loc3_ = this._btns.indexOf(_loc2_);
               this._btns.splice(_loc3_,1);
            }
         }
         this.draw();
      }
   }
}

