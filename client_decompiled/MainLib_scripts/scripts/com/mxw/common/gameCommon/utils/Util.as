package com.mxw.common.gameCommon.utils
{
   import com.mxw.common.API;
   import com.mxw.uifl.utils.TraceUtil;
   import flash.external.ExternalInterface;
   import flash.filters.GlowFilter;
   import flash.net.LocalConnection;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import flash.system.ApplicationDomain;
   import flash.utils.ByteArray;
   import flash.utils.getTimer;
   
   public class Util
   {
      
      public static var CE_TIMER:int = 0;
      
      public function Util()
      {
         super();
      }
      
      public static function random(param1:Number) : Number
      {
         return Math.floor(Math.random() * param1);
      }
      
      public static function formatTime(param1:int) : String
      {
         var _loc2_:String = "";
         var _loc3_:int = param1 / 1000;
         var _loc4_:String = "";
         var _loc5_:String = "";
         if(_loc3_ > 3599)
         {
            _loc4_ = "59";
            _loc5_ = "59";
         }
         else
         {
            _loc4_ = String(_loc3_ / 60 + 100).slice(1,3);
            _loc5_ = String(_loc3_ % 60 + 100).slice(1,3);
         }
         return _loc4_ + ":" + _loc5_;
      }
      
      public static function throwInternalError(param1:String) : void
      {
         var str:String = param1;
         try
         {
            throw new Error(str);
         }
         catch(e:Error)
         {
            TraceUtil.debugTrace(e.getStackTrace());
         }
      }
      
      public static function lpad(param1:int, param2:int, param3:String = "0") : String
      {
         var _loc4_:String = String(param1);
         var _loc5_:int = _loc4_.length;
         if(_loc5_ < param2)
         {
            _loc4_ = new Array(param2 - _loc5_ + 1).join(param3) + _loc4_;
         }
         return _loc4_;
      }
      
      public static function getClass(param1:String) : Class
      {
         return ApplicationDomain.currentDomain.getDefinition(param1) as Class;
      }
      
      public static function CE_Mark() : Boolean
      {
         CE_TIMER = getTimer();
         return true;
      }
      
      public static function CE_Check() : void
      {
         if(CE_TIMER == 0)
         {
            API.world.ceForbid = true;
         }
         CE_Init();
      }
      
      public static function escapeHTML(param1:String) : String
      {
         return param1.replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;");
      }
      
      public static function CE_Init() : void
      {
         CE_TIMER = 0;
      }
      
      public static function getFilter(param1:uint = 0) : Array
      {
         var _loc2_:GlowFilter = new GlowFilter();
         _loc2_.blurX = 3;
         _loc2_.blurY = 3;
         _loc2_.alpha = 1;
         _loc2_.strength = 6;
         _loc2_.color = param1;
         return [_loc2_];
      }
      
      public static function formatNum(param1:int, param2:int) : String
      {
         var _loc3_:String = String(param1 + Math.pow(10,param2));
         return _loc3_.slice(_loc3_.length - param2,_loc3_.length);
      }
      
      public static function arrayMax(param1:Array) : Number
      {
         var _loc2_:Number = Number.MIN_VALUE;
         if(param1 == null)
         {
            return _loc2_;
         }
         if(param1.length == 0)
         {
            return _loc2_;
         }
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            if(_loc2_ < parseFloat(param1[_loc3_]))
            {
               _loc2_ = Number(param1[_loc3_]);
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      public static function mergeObjects(... rest) : Object
      {
         var _loc5_:Object = null;
         var _loc6_:String = null;
         var _loc2_:Object = {};
         var _loc3_:uint = uint(rest.length);
         var _loc4_:uint = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = rest[_loc4_];
            for(_loc6_ in _loc5_)
            {
               if(_loc2_[_loc6_] == null)
               {
                  _loc2_[_loc6_] = rest[_loc4_][_loc6_];
               }
            }
            _loc4_++;
         }
         return _loc2_;
      }
      
      public static function GC() : void
      {
         try
         {
            new LocalConnection().connect("gcConnent");
            new LocalConnection().connect("gcConnent");
         }
         catch(e:*)
         {
         }
      }
      
      public static function goURL(param1:String, param2:String = "_blank", param3:String = "") : void
      {
         var url:String = param1;
         var window:String = param2;
         var features:String = param3;
         try
         {
            if(!ExternalInterface.available)
            {
               throw new Error();
            }
            if(window)
            {
               ExternalInterface.call("window.open",url,window,features);
            }
         }
         catch(e:Error)
         {
            navigateToURL(new URLRequest(url),window);
         }
      }
      
      public static function deepCloneObject(param1:Object) : Object
      {
         var _loc2_:ByteArray = new ByteArray();
         _loc2_.writeObject(param1);
         _loc2_.position = 0;
         return _loc2_.readObject();
      }
      
      public static function randomRange(param1:Number, param2:Number) : Number
      {
         return random(param2 - param1) + param1;
      }
      
      public static function cloneObject(param1:Object) : Object
      {
         var _loc3_:String = null;
         var _loc2_:Object = {};
         for(_loc3_ in param1)
         {
            _loc2_[_loc3_] = param1[_loc3_];
         }
         return _loc2_;
      }
      
      public static function format(param1:String, param2:Object) : String
      {
         var i:int = 0;
         var str:String = param1;
         var json:Object = param2;
         if(arguments.length > 1)
         {
            if(typeof json == "object")
            {
               str = str.replace(/#\{([^\{\}]+)\}/g,function(param1:*, param2:*):*
               {
                  var _loc3_:* = json[param2];
                  if(typeof _loc3_ == "function")
                  {
                     _loc3_ = _loc3_(param2);
                  }
                  return typeof _loc3_ == "undefined" ? "" : _loc3_;
               });
            }
            else if(typeof json != "undefined")
            {
               i = arguments.length - 2;
               while(i > -1)
               {
                  str = str.replace(new RegExp("#\\{" + i + "\\}","g"),arguments[i + 1]);
                  i--;
               }
            }
         }
         return str;
      }
   }
}

