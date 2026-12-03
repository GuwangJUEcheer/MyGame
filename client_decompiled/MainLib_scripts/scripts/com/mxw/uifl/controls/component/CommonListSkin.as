package com.mxw.uifl.controls.component
{
   import com.mxw.uifl.base.controls.MUIComponent;
   import flash.display.DisplayObject;
   
   public class CommonListSkin extends MUIComponent
   {
      
      private var _rowNum:int = 0;
      
      private var _isStartFromTwo:Boolean;
      
      private var _bg:DisplayObject;
      
      private var _titleCls:Class;
      
      private var _rowHeight:Number;
      
      private var _titleSkin:DisplayObject;
      
      public function CommonListSkin(param1:Number = 20, param2:Boolean = false)
      {
         super();
         this._isStartFromTwo = param2;
         this._rowHeight = param1;
      }
      
      public function set titleSkin(param1:Class) : void
      {
         this._titleCls = param1;
         invalidateDisplayList();
      }
      
      override protected function updateDisplayList() : void
      {
         var _loc3_:DisplayObject = null;
         super.updateDisplayList();
         removeAllChildren();
         this._bg = new MPane_background();
         this._bg.width = _width;
         addChild(this._bg);
         if(this._titleCls)
         {
            this._titleSkin = new this._titleCls() as DisplayObject;
            addChild(this._titleSkin);
            this._titleSkin.x = 3;
            this._titleSkin.y = 3;
         }
         var _loc1_:Number = this._titleSkin ? this._titleSkin.y + this._titleSkin.height : 3;
         if(this._titleSkin)
         {
            _loc1_ = this._titleSkin.y + this._titleSkin.height;
         }
         else
         {
            _loc1_ = this._isStartFromTwo ? 3 + this._rowHeight : 3;
         }
         var _loc2_:int = 0;
         while(_loc2_ < this._rowNum)
         {
            if(_loc2_ % 2 != 0)
            {
               _loc3_ = new ListSeparator_background();
               _loc3_.x = 3;
               _loc3_.y = _loc1_;
               _loc3_.width = _width - 6;
               addChild(_loc3_);
               _loc1_ += _loc3_.height;
            }
            else
            {
               _loc1_ += this._rowHeight;
            }
            _loc2_++;
         }
         _height = _loc1_ + 3;
         this._bg.height = _height;
      }
      
      public function set rowNum(param1:Number) : void
      {
         this._rowNum = param1;
         invalidateDisplayList();
      }
   }
}

