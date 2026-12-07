package com.mxw.uifl.controls.equip
{
   /** 神话 equipment is gone: the 装备打造 window drops its 神话属性锻造 and 神话重置 tabs (and their widths, which run parallel to the names). */
   public class MythTabRemover
   {

      private static const MYTH_TABS:Array = ["神话属性锻造","神话重置"];

      public static function remove(names:Array, widths:Array) : void
      {
         var tab:String = null;
         var index:int = 0;
         for each(tab in MYTH_TABS)
         {
            index = names.indexOf(tab);
            if(index >= 0)
            {
               names.splice(index,1);
               widths.splice(index,1);
            }
         }
      }
   }
}
