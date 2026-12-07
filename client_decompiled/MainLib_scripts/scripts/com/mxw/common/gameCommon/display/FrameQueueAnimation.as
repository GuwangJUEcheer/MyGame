package com.mxw.common.gameCommon.display
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import flash.display.BitmapData;
   
   public class FrameQueueAnimation extends Animation
   {
      
      private var _origin:Object;
      
      private var ci:CharacterItem;
      
      protected var _data:Object;
      
      public var controlParam:Object;
      
      private var _removeWhileChangeMap:Boolean;
      
      public function FrameQueueAnimation(param1:Boolean = false)
      {
         super();
         this._removeWhileChangeMap = param1;
         this.ci = new CharacterItem();
         addChild(this.ci);
      }
      
      public static function isFrameQueueData(param1:Object) : Boolean
      {
         return param1[0] != null;
      }
      
      public static function fromObject(param1:Object) : FrameQueueAnimation
      {
         var _loc2_:FrameQueueAnimation = new FrameQueueAnimation();
         _loc2_.data = param1;
         return _loc2_;
      }
      
      public static function getTotalFrames(param1:Object) : int
      {
         var _loc3_:String = null;
         var _loc2_:int = 0;
         for(_loc3_ in param1)
         {
            if(!isNaN(parseInt(_loc3_)))
            {
               _loc2_++;
            }
         }
         return _loc2_;
      }
      
      override public function get delay() : int
      {
         return _crtDelays[_frame];
      }
      
      public function generateCharacterItem(param1:int) : void
      {
         var _loc2_:Object = ObjectAccessor.getFromObject(this._data,[param1]);
         var _loc3_:Object = ObjectAccessor.getFromObject(_loc2_,"origin");
         var _loc4_:BitmapData = SwfLibManager.getInstance().getBitmapDataFromClassName(ObjectAccessor.getFromObject(_loc2_,["value","className"]));
         if(_loc4_ == null)
         {
            _waitingRes = true;
            this.ci.data = null;
            if(ObjectAccessor.getFromObject(_loc2_,["value","className"]) != null)
            {
               SwfLibManager.getInstance().addSwfToLoad(ImgUtil.getFullSwfName(ObjectAccessor.getFromObject(_loc2_,["value","swfName"])),true,this._removeWhileChangeMap);
            }
         }
         else
         {
            _waitingRes = false;
            this.ci.data = _loc4_;
         }
         this.ci.setOrigin(_loc3_);
         this._origin = _loc3_;
      }
      
      override public function get allActions() : Array
      {
         return null;
      }
      
      public function get origin() : Object
      {
         return this._origin;
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function set data(param1:Object) : void
      {
         this._data = param1;
         this.calculate();
         play();
         this.render();
      }
      
      protected function calculate() : void
      {
         var _loc2_:String = null;
         var _loc1_:Object = this._data;
         _crtTotalFrame = 0;
         _crtDelays = [];
         if(_loc1_)
         {
            for(_loc2_ in _loc1_)
            {
               if(!isNaN(parseInt(_loc2_)))
               {
                  var _loc6_:int = int(_crtTotalFrame + 1);
                  _crtTotalFrame = _loc6_;
                  _crtDelays[_loc2_] = ObjectAccessor.getFromObject(_loc1_,[_loc2_,"delay"]) || 100;
               }
            }
         }
      }
      
      override public function render() : void
      {
         this.generateCharacterItem(_frame);
      }
      
      override public function get totalFrames() : int
      {
         return _crtTotalFrame;
      }
   }
}

