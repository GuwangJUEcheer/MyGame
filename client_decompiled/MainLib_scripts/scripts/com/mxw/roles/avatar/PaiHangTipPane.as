package com.mxw.roles.avatar
{
   import com.mxw.common.gameCommon.utils.DisplayUtil;
   import com.mxw.common.tools.PicTool;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   
   public class PaiHangTipPane extends Sprite
   {
      
      public function PaiHangTipPane()
      {
         super();
         this.mouseEnabled = this.mouseChildren = false;
      }
      
      public function update(param1:Array) : void
      {
         this.redraw(param1);
      }
      
      private function redraw(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         DisplayUtil.removeAllChildren(this);
         if(Boolean(param1) && param1.length > 0)
         {
            _loc2_ = int(param1.length - 1);
            while(_loc2_ >= 0)
            {
               _loc3_ = PicTool.getPaiHangIcon(param1[_loc2_]);
               if(!_loc3_)
               {
                  _loc3_ = PicTool.getPaiHang3V3Icon(param1[_loc2_] - 30);
               }
               if(_loc3_)
               {
                  addChild(_loc3_);
                  _loc3_.mouseChildren = _loc3_.mouseEnabled = false;
                  _loc3_.y = -(param1.length - 1 - _loc2_) * 28;
               }
               _loc2_--;
            }
         }
      }
   }
}

