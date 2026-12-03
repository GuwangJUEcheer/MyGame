package com.mxw.roles.aura
{
   import com.mxw.common.gameCommon.display.MCFromDatDefine;
   import com.mxw.common.ui.aLayer.ALayerType;
   import com.mxw.common.ui.aLayer.IALayerItem;
   
   public class AuraLayerItem extends MCFromDatDefine implements IALayerItem
   {
      
      protected var _aLayerIndex:int;
      
      protected var _inLayerNow:Boolean = false;
      
      protected var _aLayerDepth:int;
      
      public function AuraLayerItem(param1:String)
      {
         super(param1);
      }
      
      public function get aLayerIndex() : int
      {
         return this._aLayerIndex;
      }
      
      public function set aLayerIndex(param1:int) : void
      {
         this._aLayerIndex = param1;
      }
      
      public function get inLayerNow() : Boolean
      {
         return this._inLayerNow;
      }
      
      public function get aLayerDepth() : int
      {
         return this._aLayerDepth;
      }
      
      public function set aLayerDepth(param1:int) : void
      {
         this._aLayerDepth = param1;
      }
      
      public function get aLayerType() : int
      {
         return ALayerType.BOTTOM;
      }
      
      public function set inLayerNow(param1:Boolean) : void
      {
         this._inLayerNow = param1;
      }
      
      public function get foothodY() : int
      {
         return 0;
      }
   }
}

