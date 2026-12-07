package com.mxw.map
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.uifl.utils.TraceUtil;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   
   public class MapTool
   {
      
      private static var _swfNames:Array = [];
      
      public function MapTool()
      {
         super();
      }
      
      public static function getObjObject(param1:String, param2:String, param3:String, param4:String) : Object
      {
         var _loc5_:Object = ImgUtil.getImg(ImgType.Obj,param1);
         if(_loc5_ == null)
         {
            TraceUtil.debugTrace("Error:缺少obj oS=" + param1);
            return null;
         }
         return ObjectAccessor.getFromObject(_loc5_,[param2,param3,param4]);
      }
      
      public static function getObj(param1:String, param2:String, param3:String, param4:String) : *
      {
         var _loc6_:Object = null;
         var _loc7_:* = undefined;
         var _loc5_:Object = getObjObject(param1,param2,param3,param4);
         if(FrameQueueAnimation.getTotalFrames(_loc5_) == 1)
         {
            _loc5_ = _loc5_[0];
            _loc6_ = _loc5_.origin;
            _loc7_ = new ByteArrayImage(null,true);
            _loc7_.data = _loc5_.value;
            _loc7_.origin = _loc6_;
            return _loc7_;
         }
         _loc7_ = new FrameQueueAnimation(true);
         _loc7_.data = _loc5_;
         return _loc7_;
      }
      
      public static function getBackObject(param1:String, param2:int, param3:int) : Object
      {
         var _loc4_:Object = ImgUtil.getImg(ImgType.Back,param1);
         if(_loc4_ == null)
         {
            return null;
         }
         return _loc4_["back"][param2];
      }
      
      public static function getTile(param1:String, param2:String, param3:int) : DisplayObject
      {
         var _loc4_:Object = getTileObject(param1,param2,param3);
         var _loc5_:Object = _loc4_.origin;
         var _loc6_:ByteArrayImage = new ByteArrayImage(null,true);
         _loc6_.data = _loc4_.value;
         _loc6_.origin = _loc5_;
         return _loc6_;
      }
      
      public static function getPortal(param1:int) : DisplayObject
      {
         var _loc2_:* = undefined;
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         switch(param1)
         {
            case 2:
            case 7:
               _loc2_ = new FrameQueueAnimation();
               _loc3_ = ImgUtil.getImg(ImgType.Etc,"effects");
               _loc2_.data = ObjectAccessor.getFromObject(_loc3_,"portalPV");
               break;
            case 10:
               _loc2_ = new FrameQueueAnimation();
               _loc3_ = ImgUtil.getImg(ImgType.Etc,"effects");
               _loc2_.data = ObjectAccessor.getFromObject(_loc3_,"portalPH");
               break;
            default:
               _loc2_ = new MovieClip();
               _loc4_ = 40;
               _loc5_ = 40;
               _loc2_.graphics.beginFill(16776960,0.5);
               _loc2_.graphics.drawRect(-_loc4_ / 2,-_loc4_ / 2,_loc4_,_loc5_);
               _loc2_.graphics.endFill();
         }
         return _loc2_;
      }
      
      private static function addSwfName(param1:String) : void
      {
         if(_swfNames.indexOf(param1) == -1)
         {
            _swfNames.push(param1);
         }
      }
      
      public static function getTileObject(param1:String, param2:String, param3:int) : Object
      {
         var _loc4_:Object = ImgUtil.getImg(ImgType.Tile,param1);
         if(_loc4_ == null)
         {
            TraceUtil.debugTrace("Error:缺少tile tS=" + param1);
            return null;
         }
         return _loc4_[param2][param3];
      }
      
      public static function getNumSwfToLoad() : int
      {
         var _loc2_:String = null;
         var _loc3_:int = 0;
         var _loc1_:int = 0;
         for each(_loc2_ in _swfNames)
         {
            _loc3_ = SwfLibManager.getInstance().hasSWfLoaded(_loc2_);
            if(_loc3_ != 2 || _loc3_ != 3)
            {
               _loc1_++;
            }
         }
         return _loc1_;
      }
      
      public static function fullAllSwfNames() : void
      {
         var _loc1_:String = null;
         for(_loc1_ in _swfNames)
         {
            _swfNames[_loc1_] = ImgUtil.getFullSwfName(_swfNames[_loc1_]);
         }
      }
      
      public static function clearSwfNames() : void
      {
         _swfNames = [];
      }
      
      public static function getSwfNames() : Array
      {
         return _swfNames;
      }
      
      public static function getBack(param1:String, param2:int, param3:int) : ByteArrayImage
      {
         var _loc4_:Object = getBackObject(param1,param2,param3);
         if(_loc4_ == null)
         {
            return null;
         }
         var _loc5_:Object = _loc4_.origin;
         var _loc6_:ByteArrayImage = new ByteArrayImage(null,true);
         _loc6_.data = _loc4_.value;
         _loc6_.origin = _loc5_;
         return _loc6_;
      }
   }
}

