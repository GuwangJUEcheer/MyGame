package com.mxw.uifl.controls.familly
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.controls.component.CommonItemRenderer;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class FamillyMemberItemRender extends CommonItemRenderer
   {
      
      private var _levelLable:MLabel;
      
      private var _gongXianLabel:MLabel;
      
      private var _shengWangLabel:MLabel;
      
      private var _nameLabel:MLabel;
      
      private var _killBossLabel:MLabel;
      
      private var _wuGongLabel:MLabel;
      
      private var _chengJiuLabel:MLabel;
      
      private var _zhiWuLabel:MLabel;
      
      private var _jingMaiLabel:MLabel;
      
      public function FamillyMemberItemRender()
      {
         super(599,23);
      }
      
      override protected function clickHandler(param1:MouseEvent) : void
      {
         super.clickHandler(param1);
         var _loc2_:Point = new Point(param1.stageX,param1.stageY);
         var _loc3_:FamillyManager = FamillyManager.getInstance();
         if(_loc3_.isManager)
         {
            _loc3_.showMenu(_loc2_,FamillyManager.famillyManagerMenuNames,FamillyManager.FAMILLY_MANAGER);
         }
         else if(_data.id == _loc3_.myFamillyInfo.leaderId)
         {
            _loc3_.showMenu(_loc2_,FamillyManager.famillyMemberMenuNames.concat(["",{
               "name":FamillyManager.famillyTanHeZhuZhang,
               "color":16711680
            }]),FamillyManager.FAMILLY_MEMBER);
         }
         else
         {
            _loc3_.showMenu(_loc2_,FamillyManager.famillyMemberMenuNames,FamillyManager.FAMILLY_MEMBER);
         }
      }
      
      override public function set data(param1:Object) : void
      {
         var _loc2_:Date = null;
         super.data = param1;
         if(_data.channelId < 0)
         {
            if(_data.logoutTime)
            {
               createTip();
               this._nameLabel.color = 13421772;
               _loc2_ = _data.logoutTime as Date;
               _toolTip.text = CN.FAMILLY_MANAGER_LAST_OFFLIAN_TIME + _loc2_.fullYear + "-" + (_loc2_.month + 1) + "-" + _loc2_.date;
            }
         }
         else
         {
            this._nameLabel.color = UIConfig.UI_GREEN;
            createTip();
            _toolTip.text = "[" + _data.channelId + CN.LINE + "]" + _data.name;
         }
         this._nameLabel.text = _data.name;
         this._levelLable.text = _data.level + "";
         this._zhiWuLabel.htmlText = FamillyManager.getInstance().getRankName(_data.rank);
         this._wuGongLabel.text = _data.skillValue + "";
         this._jingMaiLabel.text = _data.maiValue + "";
         this._chengJiuLabel.text = _data.chengjiuValue + "";
         this._shengWangLabel.text = _data.shengwangValue + "";
         this._killBossLabel.text = _data.bossValue + "";
         this._gongXianLabel.text = _data.contriValue + "";
      }
      
      override protected function createItem() : void
      {
         super.createItem();
         var _loc1_:Number = 0;
         var _loc2_:Number = 70;
         this._nameLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_GREEN);
         _loc1_ += _loc2_;
         _loc2_ = 55;
         this._levelLable = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 65;
         this._zhiWuLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_ZHI_SE);
         _loc1_ += _loc2_;
         _loc2_ = 70;
         this._wuGongLabel = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 70;
         this._jingMaiLabel = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 70;
         this._chengJiuLabel = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 70;
         this._shengWangLabel = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 70;
         this._killBossLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_RED);
         _loc1_ += _loc2_;
         _loc2_ = 60;
         this._gongXianLabel = cretateLabel(_loc2_,_loc1_);
      }
   }
}

