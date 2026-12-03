package com.mxw.uifl.controls.jingMai
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MBar;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.text.TextFormat;
   import flash.utils.Dictionary;
   import flash.utils.getQualifiedClassName;
   
   public class EyeMasteryPanel extends Sprite
   {
      
      private static var _status:Object;
      
      public static const MASTERY_TAB_INDEX:int = 14;
      
      private static const BAR_CLASS:String = "MBarExpF";
      
      private static const LINE_CLASS:String = "LineHPicF";
      
      private static const SKIN_CLASS:String = "MPane_background";
      
      private static const CONTENT_CLASS:String = "MYellow_background";
      
      private static const CHAR_WINDOW_CLASS:String = "CharWindow";
      
      private static const ROWS:int = 3;
      
      private static const LABELS:Array = [["闪避","暴击","吞噬精魄"],["吞噬攻击","吞噬防御","吞噬生命"]];
      
      private static const BAR_WIDTH:int = 121;
      
      private static const FULL_BAR:int = 100000;
      
      private static const DETAIL_SKIN_MIN_Y:int = 100;
      
      private static const DETAIL_SKIN_HEIGHT:int = 155;
      
      private static const TONGSHU_WIDTH:int = 421;
      
      private static const TONGSHU_HEIGHT:int = 367;
      
      private static const CHAR_WINDOW_WIDTH:int = 517;
      
      private static const CHAR_WINDOW_HEIGHT:int = 440;
      
      private static const CHAR_CONTENT_TOP:int = 38;
      
      private static var _panels:Dictionary = new Dictionary(true);
      
      private var _window:Sprite;
      
      private var _bars:Array = [];
      
      private var _usable:Boolean = false;
      
      private var _tall:Boolean = false;
      
      private var _onMasteryTab:Boolean = false;
      
      private var _lineY:Number;
      
      private var _delta:Number;
      
      private var _movedFrom:Dictionary = new Dictionary();
      
      public function EyeMasteryPanel(param1:Sprite)
      {
         super();
         this._window = param1;
         this.measure();
         param1.addChild(this);
         param1.addEventListener(Event.REMOVED,this.onWindowRemoved);
         param1.addEventListener(Event.ADDED,this.onWindowAdded);
         this.visible = false;
      }
      
      public static function onTab(param1:Sprite, param2:int) : void
      {
         var _loc3_:EyeMasteryPanel = _panels[param1];
         if(_loc3_ == null)
         {
            _loc3_ = new EyeMasteryPanel(param1);
            _panels[param1] = _loc3_;
         }
         _loc3_._onMasteryTab = param2 == MASTERY_TAB_INDEX && !param1["readOnly"];
         _loc3_.setActive(_loc3_._onMasteryTab);
         _loc3_.show(_status);
      }
      
      public static function onStatus(param1:Object) : void
      {
         var _loc2_:EyeMasteryPanel = null;
         _status = param1;
         for each(_loc2_ in _panels)
         {
            _loc2_.show(param1);
         }
      }
      
      private static function childrenOf(param1:Sprite, param2:String) : Array
      {
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         while(_loc4_ < param1.numChildren)
         {
            if(getQualifiedClassName(param1.getChildAt(_loc4_)) == param2)
            {
               _loc3_.push(param1.getChildAt(_loc4_));
            }
            _loc4_++;
         }
         return _loc3_;
      }
      
      private function labelOf(param1:DisplayObject) : DisplayObject
      {
         return this._window.getChildAt(this._window.getChildIndex(param1) - 1);
      }
      
      private function measure() : void
      {
         var _loc1_:Array = childrenOf(this._window,BAR_CLASS);
         var _loc2_:Array = childrenOf(this._window,LINE_CLASS);
         var _loc3_:Number = NaN;
         var _loc4_:Array = [];
         var _loc5_:Array = [];
         var _loc6_:Number = NaN;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:MBar = null;
         if(_loc1_.length < 9 || _loc2_.length != 1)
         {
            return;
         }
         _loc3_ = _loc1_[1].y - _loc1_[0].y;
         _loc4_ = [this.labelOf(_loc1_[0]).x,this.labelOf(_loc1_[4]).x];
         _loc5_ = [_loc1_[0].x - _loc4_[0],_loc1_[4].x - _loc4_[1]];
         _loc6_ = _loc1_[0].y - this.labelOf(_loc1_[0]).y;
         this._lineY = _loc2_[0].y;
         this._delta = ROWS * _loc3_;
         while(_loc7_ < 2)
         {
            _loc8_ = 0;
            while(_loc8_ < ROWS)
            {
               _loc9_ = this.createBar(LABELS[_loc7_][_loc8_],_loc5_[_loc7_]);
               _loc9_.x = _loc4_[_loc7_];
               _loc9_.y = this._lineY + _loc8_ * _loc3_ + _loc6_;
               this._bars.push(_loc9_);
               _loc8_++;
            }
            _loc7_++;
         }
         this._usable = true;
      }
      
      private function createBar(param1:String, param2:Number) : MBar
      {
         var _loc3_:MBar = new MBarExpF();
         var _loc4_:TextFormat = new TextFormat();
         _loc3_.labelText = param1;
         addChild(_loc3_);
         _loc3_.width = BAR_WIDTH;
         _loc4_.color = UIConfig.UI_ORANGE;
         _loc4_.bold = false;
         _loc4_.font = LangUtil.get("COMMON_FONT");
         _loc3_.labelFormat = _loc4_;
         _loc3_.setLabelWidth(param2);
         return _loc3_;
      }
      
      private function setActive(param1:Boolean) : void
      {
         if(!this._usable)
         {
            return;
         }
         this.visible = param1;
         if(param1 != this._tall)
         {
            this._tall = param1;
            this.makeRoom(param1);
         }
      }
      
      private function makeRoom(param1:Boolean) : void
      {
         this.moveLowerControls(param1);
         Object(this._window).setSize(TONGSHU_WIDTH,TONGSHU_HEIGHT + (param1 ? this._delta : 0));
         this.fitDetailSkin();
         this._window.addEventListener(Event.ENTER_FRAME,this.onNextFrame);
         this.fitCharWindow(param1);
      }
      
      private function fitCharWindow(param1:Boolean) : void
      {
         var _loc2_:Sprite = this._window.parent != null ? this._window.parent.parent as Sprite : null;
         var _loc3_:Number = CHAR_WINDOW_HEIGHT + (param1 ? this._delta : 0);
         if(_loc2_ != null && getQualifiedClassName(_loc2_).indexOf(CHAR_WINDOW_CLASS) >= 0)
         {
            Object(_loc2_).setSize(CHAR_WINDOW_WIDTH,_loc3_);
            this.fitContentBackground(_loc2_,_loc3_);
         }
      }
      
      private function moveLowerControls(param1:Boolean) : void
      {
         var _loc2_:DisplayObject = null;
         var _loc3_:int = 0;
         var _loc4_:* = null;
         if(param1)
         {
            while(_loc3_ < this._window.numChildren)
            {
               _loc2_ = this._window.getChildAt(_loc3_);
               if(_loc2_ != this && _loc2_.y >= this._lineY - 1)
               {
                  this._movedFrom[_loc2_] = _loc2_.y;
                  _loc2_.y += this._delta;
               }
               _loc3_++;
            }
            return;
         }
         for(_loc4_ in this._movedFrom)
         {
            _loc4_.y = this._movedFrom[_loc4_];
            delete this._movedFrom[_loc4_];
         }
      }
      
      private function fitDetailSkin() : void
      {
         var _loc1_:DisplayObject = null;
         for each(_loc1_ in childrenOf(this._window,SKIN_CLASS))
         {
            if(_loc1_.y > DETAIL_SKIN_MIN_Y)
            {
               _loc1_.height = DETAIL_SKIN_HEIGHT + (this._tall ? this._delta : 0);
            }
         }
      }
      
      private function fitContentBackground(param1:Sprite, param2:Number) : void
      {
         var _loc3_:Array = childrenOf(param1,CONTENT_CLASS);
         var _loc4_:DisplayObject = _loc3_.length == 1 ? _loc3_[0] : null;
         if(_loc4_ != null)
         {
            _loc4_.height = param2 - (CHAR_WINDOW_WIDTH - _loc4_.width) / 2 - CHAR_CONTENT_TOP;
         }
      }
      
      private function onNextFrame(param1:Event) : void
      {
         this._window.removeEventListener(Event.ENTER_FRAME,this.onNextFrame);
         this.fitDetailSkin();
      }
      
      private function onWindowAdded(param1:Event) : void
      {
         if(param1.target == this._window)
         {
            if(this._onMasteryTab)
            {
               this.setActive(true);
            }
            this.fitCharWindow(this._tall);
         }
      }
      
      private function onWindowRemoved(param1:Event) : void
      {
         if(param1.target == this._window && this._tall)
         {
            this._tall = false;
            this.visible = false;
            this.makeRoom(false);
         }
      }
      
      public function show(param1:Object) : void
      {
         if(!this._usable)
         {
            return;
         }
         if(param1 == null)
         {
            this._bars[0].setData(0,FULL_BAR);
            return;
         }
         this._bars[0].setData(param1.evasion,FULL_BAR);
         this._bars[1].setData(param1.critical,FULL_BAR);
         this._bars[2].setData(param1.eaten,param1.limit);
         this._bars[3].setData(param1.eaten,param1.limit,"+" + param1.attack);
         this._bars[4].setData(param1.eaten,param1.limit,"+" + param1.defence);
         this._bars[5].setData(param1.eaten,param1.limit,"+" + param1.life);
      }
   }
}

