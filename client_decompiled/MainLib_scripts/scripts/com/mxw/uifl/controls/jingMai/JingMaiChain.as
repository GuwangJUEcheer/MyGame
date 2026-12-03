package com.mxw.uifl.controls.jingMai
{
   import flash.display.DisplayObject;
   import flash.display.Graphics;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.filters.GlowFilter;
   import flash.geom.Point;
   
   public class JingMaiChain extends Sprite
   {
      
      public var isMyBaMen:Boolean;
      
      private var _lightColors:Array = [3677713,16739584];
      
      private var _lineContainer:Shape;
      
      private var _pointItems:Array = [];
      
      private var _blackColors:Array = [3875864,6371621];
      
      private var _currentIndex:int = -1;
      
      private var _pointData:Array;
      
      public function JingMaiChain()
      {
         super();
         this._lineContainer = new Shape();
         addChildAt(this._lineContainer,0);
         this._lineContainer.filters = [new GlowFilter(3875864,1,2,2,8,1,false,false)];
      }
      
      public function initView(param1:Array, param2:int = 0) : void
      {
         var _loc6_:DisplayObject = null;
         if(param1.length < 1)
         {
            return;
         }
         this._currentIndex = param2;
         this._pointData = param1;
         var _loc3_:int = 0;
         var _loc4_:int = this.numChildren;
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = getChildAt(_loc5_);
            if(_loc6_ is PointItem)
            {
               PointItem(_loc6_).index = _loc3_;
               PointItem(_loc6_).direction = PointItemF(_loc6_)._direction;
               PointItem(_loc6_).text = this._pointData[_loc3_].name;
               PointItem(_loc6_).clickFun = this.lightPointHandler;
               this._pointItems.push(_loc6_);
               _loc3_++;
            }
            _loc5_++;
         }
         this.drawAllLine();
      }
      
      private function drawLine(param1:Point, param2:Point, param3:uint) : void
      {
         var _loc4_:Graphics = this._lineContainer.graphics;
         _loc4_.lineStyle(2,param3,1,true);
         _loc4_.moveTo(param1.x - 1,param1.y - 1);
         _loc4_.lineTo(param2.x - 1,param2.y - 1);
      }
      
      public function destroy() : void
      {
         var _loc1_:DisplayObject = null;
         while(numChildren > 0)
         {
            _loc1_ = removeChildAt(0);
            if(_loc1_ is PointItem)
            {
               PointItem(_loc1_).destroy();
            }
         }
      }
      
      private function drawAllLine() : void
      {
         var _loc3_:PointItem = null;
         var _loc4_:PointItem = null;
         this._lineContainer.graphics.clear();
         var _loc1_:int = int(this._pointItems.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this._pointItems[_loc2_];
            if(_loc3_.index <= this._currentIndex)
            {
               _loc3_.light = true;
               if(_loc3_.index > 0)
               {
                  _loc4_ = this._pointItems[_loc2_ - 1];
                  this.drawLine(_loc4_.position,_loc3_.position,this._lightColors[1]);
               }
            }
            else
            {
               _loc3_.light = false;
               if(_loc3_.index > 0)
               {
                  _loc4_ = this._pointItems[_loc2_ - 1];
                  this.drawLine(_loc4_.position,_loc3_.position,this._blackColors[1]);
               }
            }
            _loc2_++;
         }
         this._lineContainer.graphics.endFill();
      }
      
      public function set currentIndex(param1:int) : void
      {
         this._currentIndex = param1;
         this.drawAllLine();
      }
      
      public function get pointData() : Array
      {
         return this._pointData;
      }
      
      public function lightPointHandler(param1:int) : void
      {
         if(param1 > this._currentIndex && this.isMyBaMen)
         {
            JingMaiSource.getInstance().showChongMaiWindow(this._pointData[param1]);
         }
      }
   }
}

