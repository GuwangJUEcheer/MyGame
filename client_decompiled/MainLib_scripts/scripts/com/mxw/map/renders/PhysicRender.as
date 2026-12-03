package com.mxw.map.renders
{
   import com.mxw.common.gameCommon.utils.DisplayUtil;
   import com.mxw.map.data.Foothold;
   import com.mxw.map.data.LadderRope;
   import com.mxw.map.data.MapData;
   import com.mxw.map.data.Portal;
   import flash.display.Graphics;
   import flash.display.MovieClip;
   
   public class PhysicRender extends MovieClip
   {
      
      private var _data:MapData;
      
      public function PhysicRender()
      {
         super();
      }
      
      private function drawPortal(param1:Portal) : void
      {
         var _loc2_:Graphics = graphics;
         var _loc3_:int = 40;
         var _loc4_:int = 40;
         _loc2_.beginFill(16776960,0.5);
         _loc2_.drawRect(param1.x - _loc3_ / 2,param1.y - _loc3_ / 2,_loc3_,_loc4_);
         _loc2_.endFill();
      }
      
      private function drawFoothold(param1:Foothold) : void
      {
         var _loc2_:Array = [0,0,0,0,0,0,0];
         if(!param1)
         {
            return;
         }
         var _loc3_:Graphics = graphics;
         _loc3_.lineStyle(1,_loc2_[param1.index2 % 7]);
         _loc3_.moveTo(param1.x1,param1.y1);
         _loc3_.lineTo(param1.x2,param1.y2);
         _loc3_.drawRect(param1.x2,param1.y2,2,2);
      }
      
      public function set data(param1:MapData) : void
      {
         this._data = param1;
         this.draw();
      }
      
      private function drawLadderRope(param1:LadderRope) : void
      {
         var _loc2_:Graphics = graphics;
         _loc2_.lineStyle(1,255);
         _loc2_.moveTo(param1.x,param1.y1);
         _loc2_.lineTo(param1.x,param1.y2);
      }
      
      public function get data() : MapData
      {
         return this._data;
      }
      
      protected function draw() : void
      {
         var _loc2_:Foothold = null;
         var _loc4_:LadderRope = null;
         var _loc5_:Portal = null;
         graphics.clear();
         DisplayUtil.removeAllChildren(this);
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < this._data.footholds.length)
         {
            _loc2_ = this._data.footholds[_loc1_];
            this.drawFoothold(_loc2_);
            _loc1_++;
         }
         var _loc3_:Array = [this.data.leftWall,this.data.rightWall];
         for each(_loc2_ in _loc3_)
         {
            this.drawBoundary(_loc2_);
         }
         _loc1_ = 0;
         while(_loc1_ < this._data.ladderRopes.length)
         {
            _loc4_ = this._data.ladderRopes[_loc1_];
            this.drawLadderRope(_loc4_);
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < this._data.portals.length)
         {
            _loc5_ = this._data.portals[_loc1_];
            this.drawPortal(_loc5_);
            _loc1_++;
         }
      }
      
      private function drawBoundary(param1:Foothold) : void
      {
         graphics.lineStyle(1,6710886);
         graphics.moveTo(param1.x1,param1.y1);
         graphics.lineTo(param1.x2,param1.y2);
         graphics.drawRect(param1.x2,param1.y2,2,2);
      }
   }
}

