package com.mxw.uifl.controls.kuafu
{
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.Sprite;
   
   public class KuaFuCashShopCell extends Sprite implements ICellRenderer
   {
      
      public function KuaFuCashShopCell()
      {
         super();
      }
      
      public function get selected() : Boolean
      {
         return false;
      }
      
      public function get listData() : ListData
      {
         return null;
      }
      
      public function get data() : Object
      {
         return null;
      }
      
      public function set data(param1:Object) : void
      {
      }
      
      public function setMouseState(param1:String) : void
      {
      }
      
      public function set selected(param1:Boolean) : void
      {
      }
      
      public function set listData(param1:ListData) : void
      {
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
      }
   }
}

