package com.mxw.uifl.controls.familly
{
   import com.mxw.uifl.base.controls.MUIComponent;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.utils.Dictionary;
   
   public class ProgressView extends MUIComponent
   {
      
      private static var _viewMap:Dictionary;
      
      private var _label:MovieClip;
      
      public function ProgressView()
      {
         super();
      }
      
      public static function showProgress(param1:DisplayObjectContainer, param2:Number = 38) : void
      {
         var _loc3_:String = null;
         var _loc4_:ProgressView = null;
         if(_viewMap == null)
         {
            _viewMap = new Dictionary();
         }
         if(param1)
         {
            _loc3_ = param1.name;
            if(_viewMap[_loc3_] == null)
            {
               _viewMap[_loc3_] = new ProgressView();
            }
            _loc4_ = _viewMap[_loc3_];
            _loc4_.setSize(param1.width,param1.height - param2);
            _loc4_.setPosition(0,param2);
            param1.addChild(_loc4_);
         }
      }
      
      public static function hideProgress(param1:DisplayObjectContainer) : void
      {
         if(!_viewMap)
         {
            return;
         }
         var _loc2_:ProgressView = _viewMap[param1.name];
         if(_loc2_)
         {
            _loc2_.destroy();
         }
         delete _viewMap[param1.name];
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         this._label = new MLoading();
         this._label.scaleX = this._label.scaleY = 0.8;
         addChild(this._label);
      }
      
      public function destroy() : void
      {
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
         if(parent)
         {
            parent.removeChild(this);
         }
      }
      
      override protected function updateDisplayList() : void
      {
         super.updateDisplayList();
         graphics.clear();
         graphics.beginFill(0,0.3);
         graphics.drawRect(0,0,_width,_height);
         graphics.endFill();
         this._label.x = _width / 2;
         this._label.y = _height / 2;
      }
   }
}

