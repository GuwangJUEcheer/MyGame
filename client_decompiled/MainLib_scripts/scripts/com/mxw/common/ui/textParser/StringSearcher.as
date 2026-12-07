package com.mxw.common.ui.textParser
{
   import flash.text.TextField;
   
   public class StringSearcher
   {
      
      public static var startPatterns:String = "#(c|b|r|d|g|e)";
      
      public static var allPatterns:String = "#color_[0-9a-fA-F]{6,6}|(#(b|c|r|d|g|e|k))|#";
      
      public function StringSearcher()
      {
         super();
      }
      
      public static function getStartAndEndIndex2(param1:String, param2:String, param3:String = "#k") : Array
      {
         var _loc4_:Object = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc5_:RegExp = new RegExp(allPatterns,"g");
         while(null != (_loc4_ = _loc5_.exec(param1)))
         {
            if(_loc4_[0] == param2)
            {
               _loc6_ = int(_loc4_.index);
               _loc7_ = 1;
               while(null != (_loc4_ = _loc5_.exec(param1)))
               {
                  if(_loc4_[0] == param3)
                  {
                     if(--_loc7_ == 0)
                     {
                        return [_loc6_,_loc4_.index];
                     }
                  }
                  else
                  {
                     _loc7_++;
                  }
               }
               return [_loc6_,getHtmlIndex(param1,param1.length - 1)];
            }
         }
         return null;
      }
      
      public static function getHtmlIndex(param1:String, param2:int) : int
      {
         var _loc3_:String = "$@##$@";
         var _loc4_:TextField = new TextField();
         _loc4_.htmlText = param1;
         _loc4_.replaceText(param2,param2,_loc3_);
         return _loc4_.htmlText.indexOf(_loc3_);
      }
      
      public static function getStartAndEndIndex(param1:String, param2:String, param3:String) : Array
      {
         var _loc9_:Object = null;
         var _loc10_:Object = null;
         var _loc4_:RegExp = new RegExp(param2,"");
         var _loc5_:RegExp = new RegExp(param3,"");
         var _loc6_:int = -1;
         var _loc7_:int = -1;
         var _loc8_:Array = new Array();
         _loc8_.push(0);
         while(null != (_loc9_ = _loc4_.exec(param1)))
         {
            _loc6_ = int(_loc9_.index);
            param1 = param1.replace(_loc4_,"");
            if(_loc6_ != -1)
            {
               if(null != (_loc10_ = _loc5_.exec(param1)))
               {
                  _loc7_ = int(_loc10_.index);
                  param1 = param1.replace(_loc5_,"");
                  _loc8_.push({
                     "start":_loc6_,
                     "end":_loc7_,
                     "match":_loc9_[0]
                  });
               }
               else
               {
                  _loc8_.push({
                     "start":_loc6_,
                     "end":param1.length,
                     "match":_loc9_[0]
                  });
               }
            }
         }
         _loc8_[0] = param1;
         return _loc8_;
      }
      
      public static function deleteChars(param1:String, param2:int, param3:RegExp) : String
      {
         var _loc4_:String = param1.substring(0,param2);
         var _loc5_:String = param1.substring(param2);
         _loc5_ = _loc5_.replace(param3,"");
         return _loc4_.concat(_loc5_);
      }
   }
}

