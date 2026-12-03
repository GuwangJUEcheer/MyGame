package com.mxw.uifl.base.controls
{
   import com.mxw.uifl.api.IButton;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class TabButtonBar extends MUIComponent
   {
      
      public static const SELECTED_BUTTON:String = "selectedButton";
      
      public var verticalGap:Number = 5;
      
      private var _selectedBtn:IButton;
      
      public var left:Number = 0;
      
      private var _isHorizontal:Boolean;
      
      public var horizontalGap:Number = 1;
      
      public var buttonSize:Array;
      
      private var _dataProvider:Array;
      
      public var top:Number = 0;
      
      private var _buttonClass:Class;
      
      public function TabButtonBar(param1:Class, param2:Boolean = true)
      {
         super();
         this._buttonClass = param1;
         this._isHorizontal = param2;
      }
      
      private function selectedBtn(param1:IButton) : void
      {
         if(this._selectedBtn == param1)
         {
            return;
         }
         if(this._selectedBtn)
         {
            this._selectedBtn.enabled = true;
         }
         this._selectedBtn = param1;
         this._selectedBtn.enabled = false;
         dispatchEvent(new Event(SELECTED_BUTTON));
      }
      
      public function get selectedItem() : IButton
      {
         return this._selectedBtn;
      }
      
      private function createButtons() : void
      {
         var _loc3_:Number = NaN;
         var _loc5_:String = null;
         var _loc6_:DisplayObject = null;
         var _loc7_:Number = NaN;
         removeAllChildren();
         var _loc1_:int = int(this._dataProvider.length);
         var _loc2_:Number = this.left;
         _loc3_ = this.top;
         var _loc4_:int = 0;
         while(_loc4_ < _loc1_)
         {
            _loc5_ = this._dataProvider[_loc4_];
            _loc6_ = new this._buttonClass() as DisplayObject;
            if(_loc6_ is MButton3)
            {
               if(Boolean(this.buttonSize) && this.buttonSize.length > 0)
               {
                  _loc7_ = this.buttonSize.length == 1 ? Number(this.buttonSize[0]) : Number(this.buttonSize[_loc4_]);
                  MButton3(_loc6_).width = _loc7_;
               }
               else
               {
                  MButton3(_loc6_).isScale9Grid = true;
               }
               MButton3(_loc6_).text = _loc5_;
            }
            _loc6_.x = _loc2_;
            _loc6_.y = _loc3_;
            _loc6_.addEventListener(MouseEvent.CLICK,this.clickBtnHandler,false,0,true);
            addChild(_loc6_);
            if(this._isHorizontal)
            {
               _loc2_ += _loc6_.width + this.horizontalGap;
            }
            else
            {
               _loc3_ += _loc6_.height + this.verticalGap;
            }
            _loc4_++;
         }
      }
      
      public function addContentChild(param1:IButton) : IButton
      {
         var _loc2_:DisplayObject = null;
         if(numChildren > 0)
         {
            _loc2_ = getChildAt(numChildren - 1);
            if(this._isHorizontal)
            {
               DisplayObject(param1).x = _loc2_.x + _loc2_.width + this.horizontalGap;
               DisplayObject(param1).y = this.top;
            }
            else
            {
               DisplayObject(param1).x = this.left;
               DisplayObject(param1).y = _loc2_.y + _loc2_.height + this.verticalGap;
            }
         }
         else
         {
            DisplayObject(param1).x = this.left;
            DisplayObject(param1).y = this.top;
         }
         DisplayObject(param1).addEventListener(MouseEvent.CLICK,this.clickBtnHandler,false,0,true);
         addChild(DisplayObject(param1));
         return param1;
      }
      
      public function set selectedIndex(param1:int) : void
      {
         if(param1 >= 0 && param1 < numChildren)
         {
            this.selectedBtn(getChildAt(param1) as MButton3);
         }
      }
      
      public function getItemByIndex(param1:int) : MButton3
      {
         if(param1 >= 0 && param1 < numChildren)
         {
            return getChildAt(param1) as MButton3;
         }
         return null;
      }
      
      public function set dataProvider(param1:Array) : void
      {
         if(param1)
         {
            this._dataProvider = param1;
            this.createButtons();
         }
      }
      
      public function get selectedIndex() : int
      {
         if(this._selectedBtn)
         {
            return getChildIndex(this._selectedBtn as DisplayObject);
         }
         return -1;
      }
      
      public function get dataProvider() : Array
      {
         return this._dataProvider;
      }
      
      private function clickBtnHandler(param1:MouseEvent) : void
      {
         this.selectedBtn(param1.currentTarget as IButton);
      }
   }
}

