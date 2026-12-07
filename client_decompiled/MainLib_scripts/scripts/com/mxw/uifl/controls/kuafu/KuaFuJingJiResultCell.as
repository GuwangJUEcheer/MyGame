package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.war.PlayerEndStatics;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.controls.component.CommonItemRenderer;
   import fl.controls.listClasses.ListData;
   
   public class KuaFuJingJiResultCell extends CommonItemRenderer
   {
      
      private var _killCntLabel:MLabel;
      
      private var _rankLabel:MLabel;
      
      private var _nameLabel:MLabel;
      
      private var _beKillCntLabel:MLabel;
      
      private var _shengLiLabel:MLabel;
      
      private var _qiZhiCntLabel:MLabel;
      
      private var _duiwuLabel:MLabel;
      
      public function KuaFuJingJiResultCell()
      {
         super(530,23);
      }
      
      override protected function createItem() : void
      {
         super.createItem();
         var _loc1_:Number = 0;
         var _loc2_:Number = 60;
         this._rankLabel = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 80;
         this._nameLabel = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 80;
         this._duiwuLabel = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 80;
         this._qiZhiCntLabel = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 80;
         this._shengLiLabel = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 80;
         this._killCntLabel = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 80;
         this._beKillCntLabel = cretateLabel(_loc2_,_loc1_);
      }
      
      override public function set listData(param1:ListData) : void
      {
         super.listData = param1;
         this._rankLabel.text = _listData.index + 1 + "";
      }
      
      override public function set data(param1:Object) : void
      {
         super.data = param1;
         var _loc2_:PlayerEndStatics = _data as PlayerEndStatics;
         if(_loc2_.team == KuaFuManager.YELLOW_TEAM)
         {
            this._rankLabel.color = this._nameLabel.color = this._duiwuLabel.color = this._qiZhiCntLabel.color = this._shengLiLabel.color = this._killCntLabel.color = this._beKillCntLabel.color = UIConfig.UI_YELLOW;
            this._duiwuLabel.text = LangUtil.get("KUAFU3V3_HUANGDUI");
         }
         else
         {
            this._rankLabel.color = this._nameLabel.color = this._duiwuLabel.color = this._qiZhiCntLabel.color = this._shengLiLabel.color = this._killCntLabel.color = this._beKillCntLabel.color = UIConfig.UI_BLUE;
            this._duiwuLabel.text = LangUtil.get("KUAFU3V3_LANDUI");
         }
         this._nameLabel.text = _loc2_.playName;
         this._qiZhiCntLabel.text = _loc2_.flagOccupated + "";
         this._shengLiLabel.text = int(100 * _loc2_.killCount / (_loc2_.killCount + _loc2_.beKilledCount)) + "%";
         this._killCntLabel.text = _loc2_.killCount + "";
         this._beKillCntLabel.text = _loc2_.beKilledCount + "";
      }
   }
}

