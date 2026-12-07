package com.mxw.uifl.controls.pvp
{
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.pk.PkHero;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.controls.component.CommonItemRenderer;
   
   public class PvpRankItemRenderer extends CommonItemRenderer
   {
      
      private var _quShiLabel:MLabel;
      
      private var _rankLabel:MLabel;
      
      private var _nameLabel:MLabel;
      
      private var _levelLabel:MLabel;
      
      private var _heroData:PkHero;
      
      public function PvpRankItemRenderer()
      {
         super(320,23,null);
      }
      
      override public function set data(param1:Object) : void
      {
         this._heroData = param1 as PkHero;
         this._rankLabel.text = this._heroData.pkLevel + "";
         this._nameLabel.text = this._heroData.name + "";
         this._levelLabel.text = this._heroData.charLevel + "";
         if(this._heroData.trend == 0)
         {
            this._quShiLabel.htmlText = "<font color=\'#00ff00\'>↑</font>";
         }
         else if(this._heroData.trend == 1)
         {
            this._quShiLabel.htmlText = "<font color=\'#ff0000\'>↓</font>";
         }
         else
         {
            this._quShiLabel.htmlText = "<font color=\'#cccccc\'>-</font>";
         }
      }
      
      override protected function createItem() : void
      {
         super.createItem();
         var _loc1_:Number = 0;
         var _loc2_:Number = 40;
         this._rankLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_WHITE);
         _loc1_ += _loc2_;
         _loc2_ = 140;
         this._nameLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_ZHONG_SE);
         _loc1_ += _loc2_;
         _loc2_ = 80;
         this._levelLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_WHITE);
         _loc1_ += _loc2_;
         _loc2_ = 60;
         this._quShiLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_WHITE);
      }
   }
}

