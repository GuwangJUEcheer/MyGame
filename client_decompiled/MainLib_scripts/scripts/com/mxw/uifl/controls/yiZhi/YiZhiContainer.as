package com.mxw.uifl.controls.yiZhi
{
   import flash.display.Sprite;
   import flash.geom.Point;
   
   public class YiZhiContainer extends Sprite
   {
      
      private static const LENGTH:int = 10;
      
      private var _verticalGap:Number = 20;
      
      private var _horizontalGap:Number = 10;
      
      public function YiZhiContainer()
      {
         super();
      }
      
      public function removeCellData(param1:int) : void
      {
         var _loc4_:YiZhiStudyCell = null;
         var _loc2_:int = numChildren;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = getChildAt(_loc3_) as YiZhiStudyCell;
            if(_loc4_.cellData.id == param1)
            {
               _loc4_.destroy();
               removeChild(_loc4_);
               break;
            }
            _loc3_++;
         }
         this.updateDisplayList();
      }
      
      public function removeAllCells() : void
      {
         var _loc1_:YiZhiStudyCell = null;
         while(numChildren > 0)
         {
            _loc1_ = removeChildAt(0) as YiZhiStudyCell;
            _loc1_.destroy();
         }
      }
      
      private function updateDisplayList() : void
      {
         var _loc3_:YiZhiStudyCell = null;
         var _loc4_:Point = null;
         var _loc1_:int = numChildren;
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = getChildAt(_loc2_) as YiZhiStudyCell;
            _loc4_ = this.getYiZhiPoint(_loc2_);
            _loc3_.x = _loc4_.x;
            _loc3_.y = _loc4_.y;
            _loc2_++;
         }
      }
      
      public function getYiZhiPoint(param1:int) : Point
      {
         var _loc2_:Point = new Point();
         _loc2_.x = int(param1 % LENGTH) * (62 + this._horizontalGap);
         _loc2_.y = int(param1 / LENGTH) * (62 + this._verticalGap);
         return _loc2_;
      }
      
      public function setData(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:YiZhiStudyCell = null;
         this.removeAllCells();
         if(param1)
         {
            _loc2_ = int(param1.length);
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               _loc4_ = new YiZhiStudyCell(YiZhiData.getYiZhiData(param1[_loc3_]),_loc3_);
               addChild(_loc4_);
               _loc3_++;
            }
            this.updateDisplayList();
         }
      }
      
      public function addCellData(param1:YiZhiData) : void
      {
         var _loc2_:YiZhiStudyCell = new YiZhiStudyCell(param1,numChildren);
         addChild(_loc2_);
         this.updateDisplayList();
      }
   }
}

