package com.mxw.uifl.controls.familly
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.JobTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.controls.component.CommonItemRenderer;
   
   public class SearchPlayerItemRenderer extends CommonItemRenderer
   {
      
      private var _jiaZhuLabel:MLabel;
      
      private var _nameLabel:MLabel;
      
      private var _levelLabel:MLabel;
      
      public function SearchPlayerItemRenderer()
      {
         super(260,23);
      }
      
      override protected function createItem() : void
      {
         super.createItem();
         var _loc1_:Number = 0;
         var _loc2_:Number = 135;
         this._nameLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_BLUE);
         _loc1_ += _loc2_;
         _loc2_ = 53;
         this._levelLabel = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 60;
         this._jiaZhuLabel = cretateLabel(_loc2_,_loc1_);
      }
      
      override public function set data(param1:Object) : void
      {
         super.data = param1;
         this._nameLabel.text = "[" + _data.channelId + CN.COMMON_XIAN + "]" + _data.charName;
         this._levelLabel.text = _data.charLevel + "";
         this._jiaZhuLabel.text = JobTool.getJobName(_data.jobId);
      }
   }
}

