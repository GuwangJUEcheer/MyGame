package com.mxw.uifl.controls.familly
{
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.controls.component.CommonItemRenderer;
   
   public class FamillyItemRenderer extends CommonItemRenderer
   {
      
      private var _levelLable:MLabel;
      
      private var _nameLabel:MLabel;
      
      private var _gongXianLabel:MLabel;
      
      private var _caifuLabel:MLabel;
      
      private var _zhiyeLabel:MLabel;
      
      public function FamillyItemRenderer()
      {
         super(362,23);
      }
      
      override public function set data(param1:Object) : void
      {
         super.data = param1;
         this._nameLabel.text = _data.name;
         this._levelLable.text = _data.level + "";
         this._zhiyeLabel.htmlText = FamillyManager.getInstance().getRankName(_data.rank);
         this._gongXianLabel.text = _data.contriValue + "";
         this._caifuLabel.text = _data.leftContriValue + "";
      }
      
      override protected function createItem() : void
      {
         super.createItem();
         var _loc1_:Number = 0;
         var _loc2_:Number = 110;
         this._nameLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_GREEN);
         _loc1_ += _loc2_ + 2;
         _loc2_ = 58;
         this._levelLable = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_ + 2;
         _loc2_ = 64;
         this._zhiyeLabel = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_ + 2;
         _loc2_ = 64;
         this._gongXianLabel = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_ + 2;
         _loc2_ = 64;
         this._caifuLabel = cretateLabel(_loc2_,_loc1_);
      }
   }
}

